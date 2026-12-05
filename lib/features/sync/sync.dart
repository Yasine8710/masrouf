import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local_db.dart';
import '../../core/supabase.dart';
import '../budgets/budgets_store.dart';
import '../envelopes/envelopes_store.dart';
import '../shared/shared.dart';
import '../recurring/recurring_store.dart';
import '../transactions/transactions_store.dart';
import 'supabase_sync.dart';

/// Sends local changes to the server. Each change is an upsert or delete by
/// id, so sending the same change twice leaves one copy.
abstract class RemoteSync {
  /// Throws when the server can't be reached; the changes stay pending.
  Future<void> push(List<PendingChange> changes);

  /// Everything the signed-in user has on the server, as local entries
  /// (data set, version 0). Used to fill an empty phone after sign in.
  Future<List<PendingChange>> pull();
}

/// The server for the signed-in user; null when signed out (changes wait).
final remoteSyncProvider = Provider<RemoteSync?>((ref) {
  final db = ref.watch(dbProvider);
  return db == null ? null : SupabaseSync(db);
});

class SyncStatus {
  const SyncStatus({required this.pending, required this.online});

  /// Local changes the server does not have yet.
  final int pending;

  /// False when there is no server to sync with yet (not signed in).
  final bool online;
}

final syncProvider = AsyncNotifierProvider<SyncNotifier, SyncStatus>(
  SyncNotifier.new,
);

class SyncNotifier extends AsyncNotifier<SyncStatus> {
  @override
  Future<SyncStatus> build() async {
    // Signing in rebuilds this, which pushes what waited while signed out.
    ref.watch(remoteSyncProvider);
    // Stores write the database before updating state, so a change here
    // is already on disk.
    ref.listen(transactionsProvider, (_, _) => sync());
    ref.listen(recurringProvider, (_, _) => sync());
    ref.listen(envelopesProvider, (_, _) => sync());
    ref.listen(budgetsProvider, (_, _) => sync());
    ref.listen(sharedProvider, (_, _) => sync());
    return _push();
  }

  /// Pushes pending changes now.
  // shortcut: retries at start, after each change and on tap; add a
  // network listener (connectivity_plus) to retry when the phone reconnects.
  Future<void> sync() async => state = AsyncData(await _push());

  Future<SyncStatus> _push() async {
    final db = ref.read(localDbProvider);
    final remote = ref.read(remoteSyncProvider);
    if (db == null) return SyncStatus(pending: 0, online: remote != null);
    if (remote != null && await db.isEmpty()) {
      // New phone or fresh sign in: bring the account's data down first.
      try {
        final pulled = await remote.pull();
        await db.restore(pulled);
        if (pulled.isNotEmpty) {
          ref
            ..invalidate(transactionsProvider)
            ..invalidate(recurringProvider)
            ..invalidate(envelopesProvider)
            ..invalidate(budgetsProvider)
            ..invalidate(sharedProvider);
        }
      } catch (_) {
        // Offline: try again on the next sync.
      }
    }
    if (remote != null) {
      final changes = await db.pending();
      if (changes.isNotEmpty) {
        try {
          await remote.push(changes);
          await db.markSynced(changes);
        } catch (_) {
          // Offline or server error: everything stays pending for next time.
        }
      }
    }
    return SyncStatus(pending: await db.pendingCount(), online: remote != null);
  }
}

/// Logs out after one last push, then clears the phone so the next account
/// doesn't see (or upload) this one's entries. Changes that could not be
/// pushed are lost; the caller warns first when [SyncStatus.pending] > 0.
Future<void> signOutAndClear(
  WidgetRef ref,
  Future<void> Function() signOut,
) async {
  await ref.read(syncProvider.notifier).sync();
  await ref.read(localDbProvider)?.clear();
  await signOut();
  ref
    ..invalidate(transactionsProvider)
    ..invalidate(recurringProvider)
    ..invalidate(envelopesProvider)
    ..invalidate(budgetsProvider)
    ..invalidate(sharedProvider);
}
