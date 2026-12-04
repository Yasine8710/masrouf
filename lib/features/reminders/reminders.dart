import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../recurring/recurring.dart';
import '../recurring/recurring_store.dart';
import '../transactions/transaction.dart';

/// A notification the day before [bill] is due in a month, at [at].
class BillReminder {
  const BillReminder(this.id, this.at, this.bill);

  final int id;
  final DateTime at;
  final Recurring bill;
}

/// Reminders for unconfirmed bills this month and next, at 9:00 the day
/// before each is due. Only the ones still ahead of [now].
List<BillReminder> billReminders(List<Recurring> all, DateTime now) {
  final out = <BillReminder>[];
  for (final offset in [0, 1]) {
    final month = DateTime(now.year, now.month + offset);
    for (final r in all) {
      if (r.isIncome || r.isDoneIn(month)) continue;
      final due = r.dueIn(month);
      final at = DateTime(due.year, due.month, due.day - 1, 9);
      if (at.isAfter(now)) out.add(BillReminder(out.length, at, r));
    }
  }
  return out;
}

/// Expenses that came back with the same category and amount in at least
/// two of the last three months (this one included) and are not recurring
/// yet. One suggestion each, on the day of the latest one.
List<Recurring> suggestRecurring(
  List<Transaction> all,
  List<Recurring> recurring,
  DateTime now,
) {
  final from = DateTime(now.year, now.month - 2);
  final seen = <String, List<Transaction>>{};
  for (final t in all) {
    // Confirmed recurring entries carry a "recurring-" id; skip them.
    if (t.isIncome || t.id.startsWith('recurring-') || t.date.isBefore(from)) {
      continue;
    }
    (seen['${t.category}|${t.millimes}'] ??= []).add(t);
  }
  final out = <Recurring>[];
  for (final group in seen.values) {
    final months = group.map((t) => monthKey(t.date)).toSet();
    if (months.length < 2) continue;
    final latest = group.reduce((a, b) => a.date.isAfter(b.date) ? a : b);
    final known = recurring.any(
      (r) =>
          !r.isIncome &&
          r.category == latest.category &&
          r.millimes == latest.millimes,
    );
    if (known) continue;
    out.add(
      Recurring(
        id: 'suggested-${latest.category}-${latest.millimes}',
        isIncome: false,
        millimes: latest.millimes,
        category: latest.category,
        day: latest.date.day,
        note: latest.note,
      ),
    );
  }
  return out;
}

/// Puts reminders on the phone. The app overrides this in main() with the
/// notifications plugin; tests and unsupported platforms keep the no-op.
abstract class ReminderScheduler {
  /// Cancels every reminder set before, then sets [reminders].
  Future<void> replaceAll(List<BillReminder> reminders);
}

class _NoScheduler implements ReminderScheduler {
  @override
  Future<void> replaceAll(List<BillReminder> reminders) async {}
}

final reminderSchedulerProvider = Provider<ReminderScheduler>(
  (ref) => _NoScheduler(),
);

/// Watched by the app shell: reschedules every time the bills change, and
/// once at start so next month's reminders get set.
final reminderSyncProvider = Provider<void>((ref) {
  ref.listen(recurringProvider, (_, next) {
    final list = next.value;
    if (list == null) return;
    ref
        .read(reminderSchedulerProvider)
        .replaceAll(billReminders(list, DateTime.now()));
  }, fireImmediately: true);
});
