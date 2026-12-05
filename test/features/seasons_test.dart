import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/seasons/seasons.dart';
import 'package:masrouf/features/transactions/transaction.dart';

void main() {
  Transaction t(int millimes, DateTime d, {bool i = false}) => Transaction(
    id: '$millimes-$d',
    isIncome: i,
    millimes: millimes,
    category: i ? 'salary' : 'food',
    date: d,
  );

  test('islamic seasons follow the Umm al-Qura calendar', () {
    final r = seasonDates(Season.ramadan, 1447);
    expect(r.start, DateTime(2026, 2, 18));
    expect(r.end, DateTime(2026, 3, 19)); // Eid al-Fitr is 20 March
    final e = seasonDates(Season.eidAdha, 1447);
    expect(e.start, DateTime(2026, 5, 18));
    expect(e.end, DateTime(2026, 5, 30)); // Eid day is 27 May
  });

  test('two Ramadans in one gregorian year (2030)', () {
    expect(nextSeason(Season.ramadan, DateTime(2030, 1, 1)).start.year, 2030);
    final second = nextSeason(Season.ramadan, DateTime(2030, 2, 15));
    expect(second.year, 1452);
    expect(second.start.year, 2030);
    expect(second.start.month, 12);
  });

  test('fixed seasons roll to next year once started', () {
    expect(
      nextSeason(Season.backToSchool, DateTime(2026, 12, 20)).start,
      DateTime(2027, 9, 1),
    );
    expect(
      nextSeason(Season.summer, DateTime(2026, 7, 1)).start,
      DateTime(2026, 7, 1),
    );
    expect(
      nextSeason(Season.summer, DateTime(2026, 7, 2)).start,
      DateTime(2027, 7, 1),
    );
  });

  test('warns 30 days ahead, not 31, and on the start day', () {
    expect(upcomingSeason(DateTime(2026, 5, 31)), isNull);
    expect(upcomingSeason(DateTime(2026, 6, 1))!.season, Season.summer);
    final today = upcomingSeason(DateTime(2026, 2, 18))!;
    expect(today.season, Season.ramadan);
    expect(daysBetween(DateTime(2026, 2, 18), today.start), 0);
    expect(upcomingSeason(DateTime(2026, 2, 19)), isNull);
  });

  test('days between ignores time of day and DST', () {
    expect(daysBetween(DateTime(2026, 3, 28, 23), DateTime(2026, 3, 30)), 2);
    expect(daysBetween(DateTime(2026, 10, 24), DateTime(2026, 10, 26)), 2);
    expect(daysBetween(DateTime(2026, 12, 31), DateTime(2027, 1, 1)), 1);
  });

  test('last season extra is spending above the month before', () {
    final summer = nextSeason(Season.summer, DateTime(2026, 6, 1));
    final all = [
      t(999000, DateTime(2025, 5, 31)), // 31 days before: ignored
      t(300000, DateTime(2025, 6, 1)), // baseline: 10 DT a day
      t(600000, DateTime(2025, 7, 1)),
      t(5000000, DateTime(2025, 7, 15), i: true), // income ignored
      t(400000, DateTime(2025, 8, 31)),
      t(777000, DateTime(2025, 9, 1)), // after: ignored
    ];
    // 1000 DT over 62 days minus 62 days at 10 DT.
    expect(lastSeasonExtra(all, summer), 380000);
    expect(lastSeasonExtra([t(1000, DateTime(2025, 6, 10))], summer), 0);
  });

  test('last Ramadan is the previous hijri year, eve of Eid included', () {
    final next = seasonDates(Season.ramadan, 1448);
    expect(
      lastSeasonExtra([
        t(200000, DateTime(2026, 3, 19)),
        t(50000, DateTime(2026, 3, 20)), // Eid al-Fitr: not Ramadan
      ], next),
      200000,
    );
  });

  test('monthly saving spreads the extra, rounded up to dinars', () {
    final start = DateTime(2026, 7, 1);
    expect(monthlySaving(380000, DateTime(2026, 6, 1), start), 380000);
    expect(monthlySaving(380000, DateTime(2026, 5, 17), start), 190000);
    expect(monthlySaving(100001, DateTime(2026, 6, 1), start), 101000);
    expect(monthlySaving(380000, start, start), 380000);
    expect(monthlySaving(0, DateTime(2026, 6, 1), start), 0);
  });
}
