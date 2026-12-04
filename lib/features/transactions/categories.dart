import '../../l10n/generated/app_localizations.dart';

// shortcut: fixed keys until categories come from the database (#3 seed,
// #8 custom categories); keep these keys in the seed so data matches.
const expenseCategories = [
  'food',
  'transport',
  'home',
  'bills',
  'health',
  'shopping',
  'leisure',
  'other',
];
const incomeCategories = ['salary', 'scholarship', 'gift', 'other'];

String categoryLabel(AppLocalizations l, String key) => switch (key) {
  'food' => l.catFood,
  'transport' => l.catTransport,
  'home' => l.catHome,
  'bills' => l.catBills,
  'health' => l.catHealth,
  'shopping' => l.catShopping,
  'leisure' => l.catLeisure,
  'salary' => l.catSalary,
  'scholarship' => l.catScholarship,
  'gift' => l.catGift,
  'other' => l.catOther,
  _ => key,
};
