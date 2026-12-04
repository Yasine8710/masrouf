import 'package:intl/intl.dart';

/// Formats a dinar amount for [languageCode] ('ar', 'fr', 'en').
/// TND has 3 decimals (millimes); trailing zero millimes are dropped
/// (12.500 -> 12.5, 12.000 -> 12). Western digits in every language: Arabic
/// formats with ar_TN, which uses 0-9 like Tunisian receipts.
String formatAmount(
  num amount,
  String languageCode, {
  String currency = 'TND',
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
  final sign = amount < 0 ? '-' : (signed && amount > 0 ? '+' : '');
  final unit = languageCode == 'ar' && currency == 'TND' ? 'د.ت' : currency;
  return '$sign${f.format(amount.abs())} $unit';
}
