import '../../l10n/generated/app_localizations.dart';

/// The default category keys, the same as `default_categories` in the
/// database (supabase/migrations), in the same order. Entries store the key;
/// the sync turns it into the user's category id on the server.
// shortcut: default categories only; custom categories (#8) need names
// from the database instead of these labels.
const expenseCategories = [
  'food',
  'coffee',
  'transport',
  'louage_taxi',
  'fuel',
  'rent',
  'bills',
  'phone_recharge',
  'internet',
  'family',
  'going_out',
  'health',
  'education',
  'clothes',
  'occasions',
  'other_expense',
];
const incomeCategories = [
  'salary',
  'freelance',
  'family_support',
  'other_income',
];

String categoryLabel(AppLocalizations l, String key) => switch (key) {
  'food' => l.catFood,
  'coffee' => l.catCoffee,
  'transport' => l.catTransport,
  'louage_taxi' => l.catLouageTaxi,
  'fuel' => l.catFuel,
  'rent' => l.catRent,
  'bills' => l.catBills,
  'phone_recharge' => l.catPhoneRecharge,
  'internet' => l.catInternet,
  'family' => l.catFamily,
  'going_out' => l.catGoingOut,
  'health' => l.catHealth,
  'education' => l.catEducation,
  'clothes' => l.catClothes,
  'occasions' => l.catOccasions,
  'other_expense' => l.catOtherExpense,
  'salary' => l.catSalary,
  'freelance' => l.catFreelance,
  'family_support' => l.catFamilySupport,
  'other_income' => l.catOtherIncome,
  _ => key,
};
