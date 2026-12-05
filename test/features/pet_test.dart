import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/pet/pet.dart';
import 'package:masrouf/features/transactions/transaction.dart';

Transaction on(DateTime d, String id) => Transaction(
  id: id,
  isIncome: false,
  millimes: 1000,
  category: 'food',
  date: d,
);

void main() {
  final today = DateTime(2026, 12, 15);
  PetMood mood(int spent) =>
      petMood(spent: spent, budget: 310000, today: today);

  test('mood follows the budget', () {
    expect(mood(100000), PetMood.healthy);
    expect(mood(250000), PetMood.worried);
    expect(mood(310001), PetMood.sick);
  });

  test('spamming entries does not lengthen the streak', () {
    final all = [for (var i = 0; i < 20; i++) on(today, '$i')];
    expect(loggingStreak(all, today), 1);
    expect(loggingStreak([...all, on(DateTime(2026, 12, 14), 'y')], today), 2);
    expect(loggingStreak([on(DateTime(2026, 12, 13), 'o')], today), 0);
    expect(petStage(14, PetMood.healthy), 2);
    expect(petStage(14, PetMood.sick), 0);
  });
}
