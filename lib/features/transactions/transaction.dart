/// One income or expense. Amounts are integer millimes, always positive;
/// [isIncome] gives the direction.
class Transaction {
  const Transaction({
    required this.id,
    required this.isIncome,
    required this.millimes,
    required this.category,
    required this.date,
    this.note = '',
  });

  final String id;
  final bool isIncome;
  final int millimes;
  final String category;
  final DateTime date; // local calendar day, time ignored
  final String note;

  /// +millimes for income, -millimes for expense.
  int get signed => isIncome ? millimes : -millimes;
}
