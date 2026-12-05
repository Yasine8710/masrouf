import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/features/recurring/recurring.dart';
import 'package:masrouf/features/recurring/recurring_store.dart';
import 'package:masrouf/features/reminders/reminders.dart';
import 'package:masrouf/features/transactions/transaction.dart';
import 'package:masrouf/features/transactions/transactions_store.dart';

Recurring bill(
  String id,
  int day, {
  bool income = false,
  Set<int> done = const {},
}) => Recurring(
  id: id,
  isIncome: income,
  millimes: 45000,
  category: income ? 'salary' : 'bills',
  day: day,
  done: done,
);

Transaction spent(
  String id,
  DateTime d, {
  int millimes = 30000,
  String category = 'going_out',
}) => Transaction(
  id: id,
  isIncome: false,
  millimes: millimes,
  category: category,
  date: d,
);

class FakeScheduler implements ReminderScheduler {
  final calls = <List<BillReminder>>[];

  @override
  Future<void> replaceAll(List<BillReminder> reminders) async =>
      calls.add(reminders);
}

void main() {
  group('billReminders', () {
    test('9:00 the day before, this month and next, bills only', () {
      final at = billReminders([
        bill('rent', 10),
        bill('pay', 25, income: true),
      ], DateTime(2026, 12, 4, 12)).map((r) => r.at);
      expect(at, [DateTime(2026, 12, 9, 9), DateTime(2027, 1, 9, 9)]);
    });

    test('skips confirmed months and times already passed', () {
      final r = billReminders([
        bill('net', 5, done: {202612}),
        bill('gym', 5),
      ], DateTime(2026, 12, 4, 10));
      // gym: Dec 4 9:00 already passed; net: December confirmed.
      expect(r.map((x) => '${x.bill.id} ${x.at}'), [
        'net 2027-01-04 09:00:00.000',
        'gym 2027-01-04 09:00:00.000',
      ]);
      expect(r.map((x) => x.id), [0, 1]); // unique ids
    });

    test('day 31 in February is the 28th, so the reminder is the 27th', () {
      expect(
        billReminders([bill('x', 31)], DateTime(2027, 2, 1)).first.at,
        DateTime(2027, 2, 27, 9),
      );
    });

    test('day 1 is reminded on the last day of the month before', () {
      expect(
        billReminders([bill('x', 1)], DateTime(2026, 12, 4)).first.at,
        DateTime(2026, 12, 31, 9),
      );
    });
  });

  group('suggestRecurring', () {
    final now = DateTime(2026, 12, 4);

    test('same category and amount in two of the last three months', () {
      final s = suggestRecurring(
        [spent('a', DateTime(2026, 10, 3)), spent('b', DateTime(2026, 11, 6))],
        const [],
        now,
      );
      expect(s.single.category, 'going_out');
      expect(s.single.millimes, 30000);
      expect(s.single.day, 6); // the latest one
      expect(s.single.isIncome, isFalse);
    });

    test('ignores twice in one month, older months, other amounts', () {
      expect(
        suggestRecurring(
          [
            spent('a', DateTime(2026, 11, 3)),
            spent('b', DateTime(2026, 11, 20)),
            spent('c', DateTime(2026, 9, 3)), // before October
            spent('d', DateTime(2026, 12, 1), millimes: 31000),
          ],
          const [],
          now,
        ),
        isEmpty,
      );
    });

    test('ignores ones already recurring, confirmed entries and income', () {
      final existing = [
        Recurring(
          id: 'r',
          isIncome: false,
          millimes: 30000,
          category: 'going_out',
          day: 3,
        ),
      ];
      expect(
        suggestRecurring(
          [
            spent('a', DateTime(2026, 10, 3)),
            spent('b', DateTime(2026, 11, 3)),
          ],
          existing,
          now,
        ),
        isEmpty,
      );
      expect(
        suggestRecurring(
          [
            spent(
              'recurring-x-202610',
              DateTime(2026, 10, 3),
              category: 'rent',
            ),
            spent(
              'recurring-x-202611',
              DateTime(2026, 11, 3),
              category: 'rent',
            ),
            Transaction(
              id: 'p1',
              isIncome: true,
              millimes: 900000,
              category: 'salary',
              date: DateTime(2026, 10, 25),
            ),
            Transaction(
              id: 'p2',
              isIncome: true,
              millimes: 900000,
              category: 'salary',
              date: DateTime(2026, 11, 25),
            ),
          ],
          const [],
          now,
        ),
        isEmpty,
      );
    });
  });

  test('reschedules when bills change', () async {
    final fake = FakeScheduler();
    final c = ProviderContainer(
      overrides: [reminderSchedulerProvider.overrideWithValue(fake)],
    );
    addTearDown(c.dispose);
    c.listen(reminderSyncProvider, (_, _) {});
    await c.read(recurringProvider.future);
    await c.read(recurringProvider.notifier).save(bill('rent', 28));
    expect(fake.calls.last.map((r) => r.bill.id), contains('rent'));
    await c.read(recurringProvider.notifier).confirm('rent', DateTime.now());
    expect(
      fake.calls.last.every(
        (r) => r.at.month != DateTime.now().month || r.bill.id != 'rent',
      ),
      isTrue,
    );
  });

  testWidgets('a repeating expense is suggested and made recurring', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MasroufApp(locale: Locale('en'))),
    );
    await tester.pumpAndSettle();
    final c = ProviderScope.containerOf(
      tester.element(find.byType(Scaffold).first),
    );
    final now = DateTime.now();
    final store = c.read(transactionsProvider.notifier);
    await store.save(
      spent('a', DateTime(now.year, now.month - 1, 7), category: 'rent'),
    );
    await store.save(
      spent('b', DateTime(now.year, now.month, 7), category: 'rent'),
    );
    c.read(routerProvider).push('/recurring');
    await tester.pumpAndSettle();

    expect(find.text('Comes back every month?'), findsOneWidget);
    await tester.tap(find.text('Make recurring'));
    await tester.pumpAndSettle();

    final r = c.read(recurringProvider).value!.single;
    expect(
      [r.category, r.millimes, r.day, r.isIncome],
      ['rent', 30000, 7, false],
    );
    expect(find.text('Comes back every month?'), findsNothing);
  });
}
