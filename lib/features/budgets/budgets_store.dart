import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/local_db.dart';

import '../transactions/transaction.dart';
import '../transactions/transactions_store.dart';

/// Monthly limit per expense category, in millimes:
/// month (first day, local) -> category key -> limit.
typedef Budgets = Map<DateTime, Map<String, int>>;

// Saved on the phone first (#19), one row per month and category; the sync
// pushes it to the server, which keeps one budget per (category, month).
final budgetsProvider = AsyncNotifierProvider<BudgetsStore, Budgets>(
  BudgetsStore.new,
);

DateTime _monthKey(DateTime d) => DateTime(d.year, d.month);

class BudgetsStore extends AsyncNotifier<Budgets> {
  @override
  Future<Budgets> build() async {
    final rows = await ref.read(localDbProvider)?.load(_kind) ?? const [];
    final budgets = <DateTime, Map<String, int>>{};
    for (final j in rows) {
      final month = DateTime.parse(j['month']! as String);
      (budgets[month] ??= {})[j['category']! as String] = j['millimes']! as int;
    }
    return budgets;
  }

  static const _kind = 'budgets';

  /// Writes one limit to the phone's database; null removes it.
  Future<void> _store(DateTime month, String category, int? millimes) async {
    final db = ref.read(localDbProvider);
    final id = '${dateOnly(month)}|$category';
    if (millimes == null) return db?.remove(_kind, id);
    await db?.put(_kind, id, {
      'month': dateOnly(month),
      'category': category,
      'millimes': millimes,
    });
  }

  /// Sets the [category] limit for [month]; null or 0 removes it.
  Future<void> setLimit(DateTime month, String category, int? millimes) async {
    await future; // a write before the first load would be overwritten by it
    final key = _monthKey(month);
    final limits = {...?state.value?[key]};
    if (millimes == null || millimes <= 0) {
      limits.remove(category);
      await _store(key, category, null);
    } else {
      limits[category] = millimes;
      await _store(key, category, millimes);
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
    final current = state.value?[key] ?? const {};
    for (final e in previous.entries) {
      if (!current.containsKey(e.key)) await _store(key, e.key, e.value);
    }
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
