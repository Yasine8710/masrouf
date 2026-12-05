import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local_db.dart';

/// One expense in a shared budget: [paidBy] paid it, [shares] says what each
/// member owes of it. The amount is the sum of the shares.
class SharedExpense {
  const SharedExpense({
    required this.id,
    required this.note,
    required this.paidBy,
    required this.shares,
  });

  final String id;
  final String note;
  final String paidBy;
  final Map<String, int> shares;

  int get millimes => shares.values.fold(0, (a, b) => a + b);

  Map<String, Object?> toJson() => {
    'id': id,
    'note': note,
    'paidBy': paidBy,
    'shares': shares,
  };

  factory SharedExpense.fromJson(Map<String, Object?> j) => SharedExpense(
    id: j['id']! as String,
    note: j['note']! as String,
    paidBy: j['paidBy']! as String,
    shares: (j['shares']! as Map).cast<String, int>(),
  );
}

/// A budget shared with a partner, roommates or family. [members] are names
/// or emails.
class SharedBudget {
  const SharedBudget({
    required this.id,
    required this.name,
    required this.members,
    this.expenses = const [],
  });

  final String id;
  final String name;
  final List<String> members;
  final List<SharedExpense> expenses;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'members': members,
    'expenses': [for (final e in expenses) e.toJson()],
  };

  factory SharedBudget.fromJson(Map<String, Object?> j) => SharedBudget(
    id: j['id']! as String,
    name: j['name']! as String,
    members: (j['members']! as List).cast<String>(),
    expenses: [
      for (final e in j['expenses']! as List)
        SharedExpense.fromJson((e as Map).cast<String, Object?>()),
    ],
  );
}

/// [millimes] split as evenly as possible between [members]; the first ones
/// take the leftover millimes, so the shares always add up.
Map<String, int> splitEqually(int millimes, List<String> members) {
  final each = millimes ~/ members.length, extra = millimes % members.length;
  return {
    for (var i = 0; i < members.length; i++)
      members[i]: each + (i < extra ? 1 : 0),
  };
}

/// What each member is owed (positive) or owes (negative).
Map<String, int> balances(SharedBudget b) {
  final out = {for (final m in b.members) m: 0};
  for (final e in b.expenses) {
    out.update(e.paidBy, (v) => v + e.millimes, ifAbsent: () => e.millimes);
    e.shares.forEach((m, s) => out.update(m, (v) => v - s, ifAbsent: () => -s));
  }
  return out;
}

typedef Transfer = ({String from, String to, int millimes});

/// Who pays whom to settle up: the biggest debtor pays the biggest creditor
/// until everyone is even.
// shortcut: greedy gives at most n-1 transfers, not always the true fewest
// (that is NP-hard); fine for a household, revisit for big groups.
List<Transfer> settleUp(Map<String, int> balances) {
  final left = {...balances}..removeWhere((_, v) => v == 0);
  final out = <Transfer>[];
  while (left.length > 1) {
    final from = left.keys.reduce((a, b) => left[a]! <= left[b]! ? a : b);
    final to = left.keys.reduce((a, b) => left[a]! >= left[b]! ? a : b);
    if (left[from]! >= 0 || left[to]! <= 0) break; // balances don't add up
    final m = min(-left[from]!, left[to]!);
    out.add((from: from, to: to, millimes: m));
    for (final (k, d) in [(from, m), (to, -m)]) {
      final v = left[k]! + d;
      v == 0 ? left.remove(k) : left[k] = v;
    }
  }
  return out;
}

// Saved on the phone only for now; the server tables exist (#23) but the
// sync does not push this kind yet.
final sharedProvider = AsyncNotifierProvider<SharedStore, List<SharedBudget>>(
  SharedStore.new,
);

class SharedStore extends AsyncNotifier<List<SharedBudget>> {
  @override
  Future<List<SharedBudget>> build() async {
    final rows = await ref.read(localDbProvider)?.load(_kind) ?? const [];
    return rows.map(SharedBudget.fromJson).toList();
  }

  static const _kind = 'shared';

  /// Adds [b], or replaces the one with the same id.
  Future<void> save(SharedBudget b) async {
    await future; // a write before the first load would be overwritten by it
    await ref.read(localDbProvider)?.put(_kind, b.id, b.toJson());
    final list = [...?state.value];
    final i = list.indexWhere((x) => x.id == b.id);
    i < 0 ? list.add(b) : list[i] = b;
    state = AsyncData(list);
  }

  Future<void> delete(String id) async {
    await future;
    await ref.read(localDbProvider)?.remove(_kind, id);
    state = AsyncData([...?state.value]..removeWhere((x) => x.id == id));
  }
}
