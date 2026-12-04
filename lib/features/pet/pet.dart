import '../transactions/transaction.dart';

enum PetMood { healthy, worried, sick }

/// Sick above the budget, worried when spending runs ahead of the month.
/// No budget ([budget] 0) means there is nothing to overspend.
PetMood petMood({
  required int spent,
  required int budget,
  required DateTime today,
}) {
  if (budget <= 0) return PetMood.healthy;
  if (spent > budget) return PetMood.sick;
  final days = DateTime(today.year, today.month + 1, 0).day;
  // 10% of the budget as slack, so rent on day 1 alone does not decide it.
  return spent * days * 10 > budget * (today.day * 10 + days)
      ? PetMood.worried
      : PetMood.healthy;
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// Consecutive days with at least one entry, ending today or yesterday.
/// Many entries on one day count once.
int loggingStreak(List<Transaction> all, DateTime today) {
  final days = {for (final t in all) _day(t.date)};
  var d = _day(today);
  if (!days.contains(d)) d = DateTime(d.year, d.month, d.day - 1);
  var streak = 0;
  while (days.contains(d)) {
    streak++;
    d = DateTime(d.year, d.month, d.day - 1);
  }
  return streak;
}

/// 0 to 3: one stage per week of streak, only while not sick.
int petStage(int streak, PetMood mood) =>
    mood == PetMood.sick ? 0 : (streak ~/ 7).clamp(0, 3);
