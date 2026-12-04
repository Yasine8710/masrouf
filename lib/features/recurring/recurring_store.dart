import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../transactions/transaction.dart';
import '../transactions/transactions_store.dart';
import 'recurring.dart';

/// The user's monthly incomes and bills, by day of month.
// shortcut: kept in memory, lost on restart; switch build/save/confirm to
// Supabase once the schema (#3) and auth (#4) land. The API stays the same.
final recurringProvider =
    AsyncNotifierProvider<RecurringStore, List<Recurring>>(RecurringStore.new);

class RecurringStore extends AsyncNotifier<List<Recurring>> {
  @override
  Future<List<Recurring>> build() async => const [];

  /// Adds [r], or replaces the one with the same id.
  Future<void> save(Recurring r) async {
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
    final r = state.value?.where((x) => x.id == id).firstOrNull;
    if (r == null || r.isDoneIn(month)) return;
    // Let the transactions store finish loading, or its build would
    // overwrite this save when nobody has opened the list yet.
    await ref.read(transactionsProvider.future);
    await ref
        .read(transactionsProvider.notifier)
        .save(
          Transaction(
            id: 'recurring-${r.id}-${monthKey(month)}',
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
