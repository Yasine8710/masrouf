import 'package:intl/intl.dart';

/// Money is stored as integer millimes (1 TND = 1000 millimes), never floats.

/// The currency chosen at onboarding. Changing it relabels, never converts.
String appCurrency = 'TND';

/// The currency as shown in [languageCode]: "د.ت" for dinars in Arabic.
String currencyLabel(String languageCode, [String? currency]) {
  final code = currency ?? appCurrency;
  return languageCode == 'ar' && code == 'TND' ? 'د.ت' : code;
}

/// Formats [millimes] for [languageCode] ('ar', 'fr', 'en'). Up to 3
/// decimals, trailing zeros dropped (12500 -> 12.5, 12000 -> 12). Western
/// digits in every language: Arabic formats with ar_TN, which uses 0-9.
String formatAmount(
  int millimes,
  String languageCode, {
  String? currency,
  bool signed = false,
}) {
  final locale = switch (languageCode) {
    'ar' => 'ar_TN',
    'fr' => 'fr_TN',
    _ => 'en',
  };
  final f = NumberFormat.decimalPattern(locale)
    ..minimumFractionDigits = 0
    ..maximumFractionDigits = 3;
  final sign = millimes < 0 ? '-' : (signed && millimes > 0 ? '+' : '');
  final unit = currencyLabel(languageCode, currency);
  return '$sign${f.format(millimes.abs() / 1000)} $unit';
}

/// [formatAmount] cut in two for display: the whole part ("4 280") and the
/// rest (",5 TND"), so the millimes and currency can be set smaller.
(String, String) splitAmount(int millimes, String languageCode) {
  final s = formatAmount(millimes, languageCode);
  final locale = switch (languageCode) {
    'ar' => 'ar_TN',
    'fr' => 'fr_TN',
    _ => 'en',
  };
  final sep = NumberFormat.decimalPattern(locale).symbols.DECIMAL_SEP;
  final unit = s.lastIndexOf(' ');
  final dot = millimes % 1000 == 0 ? -1 : s.lastIndexOf(sep, unit);
  final cut = dot < 0 ? unit : dot;
  return (s.substring(0, cut), s.substring(cut));
}

/// Parses what a person types ("12", "12.5", "12,500") into millimes.
/// Null when it is not a plain amount or has more than 3 decimals.
int? parseMillimes(String input) {
  final m = RegExp(r'^\s*(\d{1,9})(?:[.,](\d{1,3}))?\s*$').firstMatch(input);
  if (m == null) return null;
  return int.parse(m[1]!) * 1000 + int.parse((m[2] ?? '').padRight(3, '0'));
}
