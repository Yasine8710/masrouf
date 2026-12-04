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
    this.envelope,
  });

  final String id;
  final bool isIncome;
  final int millimes;
  final String category;
  final DateTime date; // local calendar day, time ignored
  final String note;

  /// Id of the cash envelope it was paid from; null for card or bank.
  final String? envelope;

  /// +millimes for income, -millimes for expense.
  int get signed => isIncome ? millimes : -millimes;

  Map<String, Object?> toJson() => {
    'id': id,
    'isIncome': isIncome,
    'millimes': millimes,
    'category': category,
    'date': dateOnly(date),
    'note': note,
    'envelope': envelope,
  };

  factory Transaction.fromJson(Map<String, Object?> j) => Transaction(
    id: j['id']! as String,
    isIncome: j['isIncome']! as bool,
    millimes: j['millimes']! as int,
    category: j['category']! as String,
    date: DateTime.parse(j['date']! as String),
    note: j['note'] as String? ?? '',
    envelope: j['envelope'] as String?,
  );
}

/// "2026-12-04": a calendar day with no time or zone.
String dateOnly(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
