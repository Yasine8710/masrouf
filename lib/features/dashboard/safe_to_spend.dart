/// Safe to spend today, in millimes:
/// (income this month - spent - upcoming bills - goal savings) / days left,
/// where days left counts today. Negative means already over; rounded down
/// so the number never promises more than there is.
int safeToSpendToday({
  required DateTime today,
  required int income,
  required int spent,
  required int upcomingBills,
  int goalSavings = 0,
}) {
  final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
  final daysLeft = daysInMonth - today.day + 1;
  final left = income - spent - upcomingBills - goalSavings;
  return (left / daysLeft).floor();
}
