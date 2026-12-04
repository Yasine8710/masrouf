import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../transactions/transaction.dart';
import '../transactions/transactions_store.dart';

/// Monthly limit per expense category, in millimes:
/// month (first day, local) -> category key -> limit.
typedef Budgets = Map<DateTime, Map<String, int>>;

// shortcut: kept in memory, lost on restart; switch build/setLimit/copy to
// Supabase once the schema (#3) and auth (#4) land. The API stays the same.
final budgetsProvider = AsyncNotifierProvider<BudgetsStore, Budgets>(
  BudgetsStore.new,
);

DateTime _monthKey(DateTime d) => DateTime(d.year, d.month);

class BudgetsStore extends AsyncNotifier<Budgets> {
  @override
  Future<Budgets> build() async => const {};

  /// Sets the [category] limit for [month]; null or 0 removes it.
  Future<void> setLimit(DateTime month, String category, int? millimes) async {
    await future; // a write before the first load would be overwritten by it
    final key = _monthKey(month);
    final limits = {...?state.value?[key]};
    if (millimes == null || millimes <= 0) {
      limits.remove(category);
    } else {
      limits[category] = millimes;
    }
    state = AsyncData({...?state.value, key: limits});
  }

  /// Copies last month's limits into [month]. Limits already set in [month]
  /// are kept. Returns false when last month had none.
  Future<bool> copyPreviousMonth(DateTime month) async {
    await future; // a write before the first load would be overwritten by it
    final key = _monthKey(month);
    final previous = state.value?[DateTime(key.year, key.month - 1)] ?? {};
    if (previous.isEmpty) return false;
    state = AsyncData({
      ...?state.value,
      key: {...previous, ...?state.value?[key]},
    });
    return true;
  }
}

/// Sum of every category limit in [month] (any day of it), in millimes.
int monthBudgetTotal(Budgets budgets, DateTime month) =>
    (budgets[_monthKey(month)] ?? const {}).values.fold(0, (a, b) => a + b);

/// Expense millimes per category in [month] (any day of it).
Map<String, int> spentByCategory(List<Transaction> all, DateTime month) {
  final spent = <String, int>{};
  for (final t in inMonth(all, month)) {
    if (!t.isIncome) spent[t.category] = (spent[t.category] ?? 0) + t.millimes;
  }
  return spent;
}

enum BudgetLevel { ok, warning, over }

/// Warning from 80% of [limit], over above 100%.
BudgetLevel budgetLevel(int spent, int limit) => spent > limit
    ? BudgetLevel.over
    : spent * 100 >= limit * 80
    ? BudgetLevel.warning
    : BudgetLevel.ok;
