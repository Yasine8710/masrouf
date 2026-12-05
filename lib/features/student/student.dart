import '../recurring/recurring.dart';

/// Percent of the allowance per expense category; the other 10% is kept.
const _split = {
  'food': 32,
  'transport': 13,
  'rent': 15,
  'bills': 4,
  'health': 3,
  'clothes': 3,
  'going_out': 5,
  'education': 8,
  'coffee': 3,
  'phone_recharge': 3,
  'other_expense': 1,
};

/// Student limits, rounded down to whole units.
Map<String, int> studentBudget(int allowanceMillimes) => {
  for (final e in _split.entries)
    e.key: allowanceMillimes * e.value ~/ 100 ~/ 1000 * 1000,
};

/// The allowance as a monthly income on [day]. One fixed id, so saving again
/// replaces it. [done] keeps months already confirmed.
const allowanceId = '6d1f3c52-8a4e-4b7a-9c31-2f0e5a7b9d10';

Recurring allowance(int millimes, int day, {Set<int> done = const {}}) =>
    Recurring(
      id: allowanceId,
      isIncome: true,
      millimes: millimes,
      category: 'other_income',
      day: day,
      done: done,
    );
