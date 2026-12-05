import 'dart:math';

import 'package:hijri/hijri_calendar.dart';

import '../../l10n/generated/app_localizations.dart';
import '../transactions/transaction.dart';

/// Spending spikes that come back every year.
enum Season { ramadan, eidAdha, backToSchool, summer }

bool _isHijri(Season s) => s == Season.ramadan || s == Season.eidAdha;

/// One occurrence of a season, [start] to [end] as local calendar days, both
/// included. [year] is the hijri year for Ramadan and Eid, else gregorian.
class SeasonDates {
  const SeasonDates(this.season, this.year, this.start, this.end);

  final Season season;
  final int year;
  final DateTime start;
  final DateTime end;
}

/// Islamic dates come from the hijri package (Umm al-Qura table).
// shortcut: Umm al-Qura can be a day off from the local moon sighting and
// covers 1356-1500 AH; fine for a 30-day warning.
SeasonDates seasonDates(Season s, int year) {
  DateTime h(int month, int day) =>
      HijriCalendar().hijriToGregorian(year, month, day);
  final (start, end) = switch (s) {
    // The whole month, up to the eve of Eid al-Fitr.
    Season.ramadan => (h(9, 1), _addDays(h(10, 1), -1)),
    // The sheep and the rest are bought in the days before Eid (the 10th).
    Season.eidAdha => (h(12, 1), h(12, 13)),
    Season.backToSchool => (DateTime(year, 9, 1), DateTime(year, 9, 30)),
    Season.summer => (DateTime(year, 7, 1), DateTime(year, 8, 31)),
  };
  return SeasonDates(s, year, start, end);
}

DateTime _addDays(DateTime d, int days) =>
    DateTime(d.year, d.month, d.day + days);

/// Calendar days from [from] to [to], safe across DST changes.
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

/// The next occurrence of [s] that starts today or later.
SeasonDates nextSeason(Season s, DateTime today) {
  var year = _isHijri(s) ? HijriCalendar.fromDate(today).hYear : today.year;
  var d = seasonDates(s, year);
  while (daysBetween(today, d.start) < 0) {
    d = seasonDates(s, ++year);
  }
  return d;
}

/// The season starting soonest within [lead] days of [today], or null.
SeasonDates? upcomingSeason(DateTime today, {int lead = 30}) {
  SeasonDates? best;
  for (final s in Season.values) {
    final d = nextSeason(s, today);
    if (daysBetween(today, d.start) > lead) continue;
    if (best == null || d.start.isBefore(best.start)) best = d;
  }
  return best;
}

/// What the previous occurrence of [d] cost above normal, in millimes:
/// expenses during it minus the daily average of the 30 days before it
/// times its length. 0 when nothing stood out.
int lastSeasonExtra(List<Transaction> all, SeasonDates d) {
  final last = seasonDates(d.season, d.year - 1);
  final length = daysBetween(last.start, last.end) + 1;
  var during = 0;
  var before = 0;
  for (final t in all) {
    if (t.isIncome) continue;
    final day = daysBetween(last.start, t.date);
    if (day >= 0 && day < length) {
      during += t.millimes;
    } else if (day >= -30 && day < 0) {
      before += t.millimes;
    }
  }
  return max(0, during - before * length ~/ 30);
}

/// Per month to put aside from [today] until [start] to cover [extra],
/// rounded up to whole dinars; at least one month.
int monthlySaving(int extra, DateTime today, DateTime start) {
  final months = max(1, (daysBetween(today, start) / 30).ceil());
  return (extra + months * 1000 - 1) ~/ (months * 1000) * 1000;
}

String seasonLabel(AppLocalizations l, Season s) => switch (s) {
  Season.ramadan => l.seasonRamadan,
  Season.eidAdha => l.seasonEidAdha,
  Season.backToSchool => l.seasonBackToSchool,
  Season.summer => l.seasonSummer,
};
