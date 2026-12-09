import '../transactions/transaction.dart';

/// One month in numbers. Amounts are integer millimes.
class Wrapped {
  const Wrapped({
    required this.income,
    required this.spent,
    required this.topCategory,
    required this.topCategoryMillimes,
    required this.biggest,
    required this.entries,
    required this.daysWithoutSpending,
  });

  final int income;
  final int spent;
  final String? topCategory;
  final int topCategoryMillimes;
  final Transaction? biggest; // biggest expense
  final int entries;

  /// Days with no expense, from the first day with any entry this month up
  /// to today: days before you started logging do not count as quiet.
  final int daysWithoutSpending;

  /// Income minus spending; negative when you spent more than came in.
  int get saved => income - spent;
}

Wrapped wrap(List<Transaction> all, DateTime today) {
  final month = all
      .where((t) => t.date.year == today.year && t.date.month == today.month)
      .toList();
  var income = 0;
  var spent = 0;
  Transaction? biggest;
  final byCategory = <String, int>{};
  final spendingDays = <int>{};
  var firstDay = today.day + 1; // no entry yet: no quiet days
  for (final t in month) {
    if (t.date.day < firstDay) firstDay = t.date.day;
    if (t.isIncome) {
      income += t.millimes;
      continue;
    }
    spent += t.millimes;
    byCategory[t.category] = (byCategory[t.category] ?? 0) + t.millimes;
    if (t.date.day <= today.day) spendingDays.add(t.date.day);
    if (biggest == null || t.millimes > biggest.millimes) biggest = t;
  }
  String? top;
  for (final e in byCategory.entries) {
    if (top == null || e.value > byCategory[top]!) top = e.key;
  }
  return Wrapped(
    income: income,
    spent: spent,
    topCategory: top,
    topCategoryMillimes: byCategory[top] ?? 0,
    biggest: biggest,
    entries: month.length,
    daysWithoutSpending: firstDay > today.day
        ? 0
        : today.day - firstDay + 1 - spendingDays.length,
  );
}
