import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/dashboard/safe_to_spend.dart';

void main() {
  int calc(
    DateTime d, {
    int income = 0,
    int spent = 0,
    int bills = 0,
    int goal = 0,
    int today = 0,
  }) => safeToSpendToday(
    today: d,
    income: income,
    spent: spent,
    upcomingBills: bills,
    goalSavings: goal,
    spentToday: today,
  );

  test('splits what is left over the days left, today included', () {
    // 30-day month, day 1: 30 days left.
    expect(calc(DateTime(2026, 11, 1), income: 900000, spent: 0), 30000);
    // day 21 of 30: 10 days left.
    expect(
      calc(
        DateTime(2026, 11, 21),
        income: 900000,
        spent: 500000,
        bills: 100000,
        goal: 100000,
      ),
      20000,
    );
  });

  test('last day of the month gets everything left', () {
    expect(calc(DateTime(2026, 12, 31), income: 100000, spent: 40000), 60000);
    expect(calc(DateTime(2028, 2, 29), income: 5000), 5000); // leap year
    expect(calc(DateTime(2027, 2, 28), income: 5000), 5000);
  });

  test('negative when over, rounded down', () {
    expect(calc(DateTime(2026, 11, 29), income: 100000, spent: 100001), -1);
    expect(calc(DateTime(2026, 11, 28), income: 10000), 3333);
  });

  test('no income: spending makes it negative, nothing spent is zero', () {
    expect(calc(DateTime(2026, 11, 30)), 0);
    expect(calc(DateTime(2026, 11, 30), spent: 2000), -2000);
  });

  test("today's spending comes off today's figure in full", () {
    // 30-day month, day 9: 22 days left. 660 TND left this morning, so
    // 30 TND a day; an 18 TND expense today leaves 12 TND, not 29.2.
    final d = DateTime(2026, 11, 9);
    expect(calc(d, income: 900000, spent: 240000), 30000);
    expect(calc(d, income: 900000, spent: 258000, today: 18000), 12000);
  });

  test('an expense bigger than what is left goes negative by all of it', () {
    final d = DateTime(2026, 11, 9); // 22 days left
    // 30 TND a day, then a 100 TND expense today: 70 TND over today.
    expect(calc(d, income: 900000, spent: 340000, today: 100000), -70000);
    // More than the whole month has left: the full overrun shows, it is
    // not split over the days left (that made it look tiny).
    expect(calc(d, income: 300000, spent: 400000, today: 400000), -100000);
    // Already over before today: the month's overrun, today's included.
    expect(calc(d, income: 300000, spent: 350000, today: 20000), -50000);
    // Exactly used up: zero, not a negative share.
    expect(calc(d, income: 300000, spent: 300000, today: 300000), 0);
  });
}
