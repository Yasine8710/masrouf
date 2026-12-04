import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local_db.dart';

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

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'millimes': millimes,
  };

  factory Envelope.fromJson(Map<String, Object?> j) => Envelope(
    id: j['id']! as String,
    name: j['name']! as String,
    millimes: j['millimes']! as int,
  );
}

// Saved on the phone first (#19); the sync pushes it to the server.
final envelopesProvider = AsyncNotifierProvider<EnvelopesStore, List<Envelope>>(
  EnvelopesStore.new,
);

class EnvelopesStore extends AsyncNotifier<List<Envelope>> {
  @override
  Future<List<Envelope>> build() async {
    final rows = await ref.read(localDbProvider)?.load(_kind) ?? const [];
    return rows.map(Envelope.fromJson).toList();
  }

  static const _kind = 'envelopes';

  /// Adds [e], or replaces the one with the same id.
  Future<void> save(Envelope e) async {
    await future; // a write before the first load would be overwritten by it
    await ref.read(localDbProvider)?.put(_kind, e.id, e.toJson());
    final list = [...?state.value];
    final i = list.indexWhere((x) => x.id == e.id);
    i < 0 ? list.add(e) : list[i] = e;
    state = AsyncData(list);
  }

  /// Removes the envelope. Its expenses stay, paid from no envelope.
  Future<void> delete(String id) async {
    await future;
    await ref.read(localDbProvider)?.remove(_kind, id);
    state = AsyncData([...?state.value]..removeWhere((x) => x.id == id));
  }
}

/// Cash left in [e]: what was put in minus every expense paid from it.
/// Negative when overspent.
int envelopeLeft(Envelope e, List<Transaction> all) => all
    .where((t) => !t.isIncome && t.envelope == e.id)
    .fold(e.millimes, (left, t) => left - t.millimes);
