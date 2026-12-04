import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../transactions/transaction.dart';

/// Cash set aside for one kind of spending ("food", "going out").
/// [millimes] is all the cash ever put in; spending is subtracted on read.
class Envelope {
  const Envelope({
    required this.id,
    required this.name,
    required this.millimes,
  });

  final String id;
  final String name;
  final int millimes;
}

// shortcut: kept in memory, lost on restart; switch build/save/delete to
// Supabase once the schema (#3) and auth (#4) land. The API stays the same.
final envelopesProvider = AsyncNotifierProvider<EnvelopesStore, List<Envelope>>(
  EnvelopesStore.new,
);

class EnvelopesStore extends AsyncNotifier<List<Envelope>> {
  @override
  Future<List<Envelope>> build() async => const [];

  /// Adds [e], or replaces the one with the same id.
  Future<void> save(Envelope e) async {
    await future; // a write before the first load would be overwritten by it
    final list = [...?state.value];
    final i = list.indexWhere((x) => x.id == e.id);
    i < 0 ? list.add(e) : list[i] = e;
    state = AsyncData(list);
  }

  /// Removes the envelope. Its expenses stay, paid from no envelope.
  Future<void> delete(String id) async {
    await future;
    state = AsyncData([...?state.value]..removeWhere((x) => x.id == id));
  }
}

/// Cash left in [e]: what was put in minus every expense paid from it.
/// Negative when overspent.
int envelopeLeft(Envelope e, List<Transaction> all) => all
    .where((t) => !t.isIncome && t.envelope == e.id)
    .fold(e.millimes, (left, t) => left - t.millimes);
