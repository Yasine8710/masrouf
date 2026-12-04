import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/ids.dart';

import '../../core/local_db.dart';

import '../transactions/transaction.dart';
import '../transactions/transactions_store.dart';
import 'recurring.dart';

/// The user's monthly incomes and bills, by day of month.
// Saved on the phone first (#19); the sync pushes it to the server.
final recurringProvider =
    AsyncNotifierProvider<RecurringStore, List<Recurring>>(RecurringStore.new);

class RecurringStore extends AsyncNotifier<List<Recurring>> {
  @override
  Future<List<Recurring>> build() async {
    final rows = await ref.read(localDbProvider)?.load(_kind) ?? const [];
    return rows.map(Recurring.fromJson).toList()
      ..sort((a, b) => a.day.compareTo(b.day));
  }

  static const _kind = 'recurring';

  /// Adds [r], or replaces the one with the same id.
  Future<void> save(Recurring r) async {
    await future; // a write before the first load would be overwritten by it
    await ref.read(localDbProvider)?.put(_kind, r.id, r.toJson());
    final list = [...?state.value]..removeWhere((x) => x.id == r.id);
    state = AsyncData(
      list
        ..add(r)
        ..sort((a, b) => a.day.compareTo(b.day)),
    );
  }

  /// Adds the transaction for [month] and marks that month done. A second
  /// confirm of the same month does nothing.
  Future<void> confirm(String id, DateTime month) async {
    await future;
    final r = state.value?.where((x) => x.id == id).firstOrNull;
    if (r == null || r.isDoneIn(month)) return;
    await ref
        .read(transactionsProvider.notifier)
        .save(
          Transaction(
            id: idFor('recurring/${r.id}/${monthKey(month)}'),
            isIncome: r.isIncome,
            millimes: r.millimes,
            category: r.category,
            date: r.dueIn(month),
            note: r.note,
          ),
        );
    await save(r.markDone(month));
  }
}

/// Millimes of bills (not incomes) in [month] that are not confirmed yet.
int upcomingBillsMillimes(List<Recurring> all, DateTime month) => all
    .where((r) => !r.isIncome && !r.isDoneIn(month))
    .fold(0, (sum, r) => sum + r.millimes);
