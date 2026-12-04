import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../budgets/budgets_store.dart';

const _key = 'onboarding';

const currencies = ['TND', 'EUR', 'USD'];

/// What the user answered on first run. Amounts are integer millimes.
class OnboardingData {
  const OnboardingData({
    required this.language,
    required this.currency,
    required this.incomeMillimes,
    required this.payday,
    required this.limits,
  });

  factory OnboardingData.fromJson(Map<String, dynamic> j) => OnboardingData(
    language: j['language'] as String,
    currency: j['currency'] as String,
    incomeMillimes: j['income'] as int,
    payday: j['payday'] as int,
    limits: Map<String, int>.from(j['limits'] as Map),
  );

  final String language;
  final String currency;
  final int incomeMillimes;
  final int payday; // 1-31
  final Map<String, int> limits; // category key -> monthly limit

  Map<String, dynamic> toJson() => {
    'language': language,
    'currency': currency,
    'income': incomeMillimes,
    'payday': payday,
    'limits': limits,
  };
}

/// Percent of the spendable amount per expense category; sums to 100.
/// Keys are the database's default categories (expenseCategories).
const _split = {
  'food': 35,
  'rent': 20,
  'transport': 15,
  'bills': 12,
  'health': 5,
  'clothes': 5,
  'going_out': 5,
  'other_expense': 3,
};

/// Suggested limits: 80% of income split by category, 20% left to save.
/// Rounded down to whole units, so the total never exceeds the 80%.
Map<String, int> starterBudget(int incomeMillimes) => {
  for (final e in _split.entries)
    e.key: incomeMillimes * 80 * e.value ~/ 10000 ~/ 1000 * 1000,
};

Future<OnboardingData?> loadOnboarding() async {
  final raw = (await SharedPreferences.getInstance()).getString(_key);
  if (raw == null) return null;
  return OnboardingData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
}

Future<void> saveOnboarding(OnboardingData data) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_key, jsonEncode(data.toJson()));
}

/// Puts the chosen limits into this month's budgets, once, when onboarding ends.
Future<void> applyStarterBudget(
  ProviderContainer container,
  OnboardingData data,
) async {
  final budgets = container.read(budgetsProvider.notifier);
  for (final e in data.limits.entries) {
    await budgets.setLimit(DateTime.now(), e.key, e.value);
  }
}
