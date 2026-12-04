/// A monthly income or bill on [day] of each month. Amounts are integer
/// millimes, always positive; [isIncome] gives the direction.
class Recurring {
  const Recurring({
    required this.id,
    required this.isIncome,
    required this.millimes,
    required this.category,
    required this.day,
    this.note = '',
    this.done = const {},
  });

  final String id;
  final bool isIncome;
  final int millimes;
  final String category;
  final int day; // 1-31, clamped to the month's last day
  final String note;
  final Set<int> done; // monthKey of each confirmed month

  /// The calendar day it falls on in [month]; day 31 in February is the 28th
  /// (or 29th).
  DateTime dueIn(DateTime month) {
    final last = DateTime(month.year, month.month + 1, 0).day;
    return DateTime(month.year, month.month, day > last ? last : day);
  }

  bool isDoneIn(DateTime month) => done.contains(monthKey(month));

  Map<String, Object?> toJson() => {
    'id': id,
    'isIncome': isIncome,
    'millimes': millimes,
    'category': category,
    'day': day,
    'note': note,
    'done': done.toList()..sort(),
  };

  factory Recurring.fromJson(Map<String, Object?> j) => Recurring(
    id: j['id']! as String,
    isIncome: j['isIncome']! as bool,
    millimes: j['millimes']! as int,
    category: j['category']! as String,
    day: j['day']! as int,
    note: j['note'] as String? ?? '',
    done: {...(j['done'] as List? ?? const []).cast<int>()},
  );

  Recurring markDone(DateTime month) => Recurring(
    id: id,
    isIncome: isIncome,
    millimes: millimes,
    category: category,
    day: day,
    note: note,
    done: {...done, monthKey(month)},
  );
}

/// 202612 for December 2026.
int monthKey(DateTime month) => month.year * 100 + month.month;
