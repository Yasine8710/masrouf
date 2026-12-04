import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local_db.dart';
import '../budgets/budgets_store.dart';
import '../envelopes/envelopes_store.dart';
import '../recurring/recurring_store.dart';
import '../transactions/transactions_store.dart';

/// Sends local changes to the server. Each change is an upsert or delete by
/// id, so sending the same change twice leaves one copy.
abstract class RemoteSync {
  /// Throws when the server can't be reached; the changes stay pending.
  Future<void> push(List<PendingChange> changes);
}

/// Null until sign-in (#4) gives the app a Supabase session.
// shortcut: no Supabase adapter yet; add one implementing RemoteSync
// (upsert/delete per kind) once the app signs in, and override this.
final remoteSyncProvider = Provider<RemoteSync?>((ref) => null);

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
    // Stores write the database before updating state, so a change here
    // is already on disk.
    ref.listen(transactionsProvider, (_, _) => sync());
    ref.listen(recurringProvider, (_, _) => sync());
    ref.listen(envelopesProvider, (_, _) => sync());
    ref.listen(budgetsProvider, (_, _) => sync());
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
