import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/transactions/transaction.dart';
import 'package:masrouf/features/wrapped/wrapped.dart';

void main() {
  test('recap covers only this month', () {
    Transaction t(
      int millimes,
      String category,
      DateTime d, {
      bool i = false,
    }) => Transaction(
      id: '$millimes',
      isIncome: i,
      millimes: millimes,
      category: category,
      date: d,
    );
    final w = wrap([
      t(900000, 'salary', DateTime(2026, 12, 1), i: true),
      t(50000, 'food', DateTime(2026, 12, 2)),
      t(60000, 'food', DateTime(2026, 12, 2)),
      t(80000, 'rent', DateTime(2026, 12, 3)),
      t(999000, 'rent', DateTime(2026, 11, 3)),
    ], DateTime(2026, 12, 5));
    expect(w.topCategory, 'food');
    expect(w.biggest!.millimes, 80000);
    expect(w.saved, 710000);
    expect(w.daysWithoutSpending, 3);
    expect(w.entries, 4);
  });
}
