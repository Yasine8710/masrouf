/// Safe to spend today, in millimes.
///
/// What was left this morning (income this month - spent before today -
/// upcoming bills - goal savings) is split over the days left, today
/// included, rounded down so it never promises more than there is. Then
/// what was spent today comes off in full: an 18 TND expense today takes
/// 18 TND off today's figure, not 18 TND spread over the rest of the month.
///
/// Once the month's money is used up, the month's whole overrun is shown,
/// not a share of it per day (that made a big overrun look tiny). Negative
/// means over: over today's share while the month still has money left,
/// or over the month.
///
/// [spent] is the month's total, today's spending included; [spentToday]
/// is the part of it dated today.
int safeToSpendToday({
  required DateTime today,
  required int income,
  required int spent,
  required int upcomingBills,
  int goalSavings = 0,
  int spentToday = 0,
}) {
  final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
  final daysLeft = daysInMonth - today.day + 1;
  final leftThisMorning =
      income - (spent - spentToday) - upcomingBills - goalSavings;
  final leftNow = leftThisMorning - spentToday;
  if (leftNow <= 0) return leftNow; // the month is used up or over
  return (leftThisMorning / daysLeft).floor() - spentToday;
}
