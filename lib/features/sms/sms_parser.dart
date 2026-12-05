/// What a bank or wallet SMS says about one payment. Fields the message does
/// not show are null; the form keeps its own default for them.
class ParsedSms {
  const ParsedSms({
    required this.millimes,
    required this.isIncome,
    this.merchant,
    this.date,
  });

  final int millimes;
  final bool isIncome;
  final String? merchant;
  final DateTime? date;
}

// Amount before or after the currency: "45,500 TND", "12.000 DT", "TND 8.5",
// "1.234,500 TND", "1 250 DT". One separator before 3 digits is millimes
// ("12.000 DT" = 12 dinars); groups of thousands count only when a decimal
// part follows them ("1.234,500") or they are split by spaces ("1 250").
const _number =
    r'(\d{1,3}(?:[ \u00a0\u202f.,]\d{3})+(?=[.,]\d{1,3}(?!\d))'
    r'|\d{1,3}(?:[ \u00a0\u202f]\d{3})+|\d+)(?:[.,](\d{1,3}))?';
final _amountAfter = RegExp(
  _number + r'\s*(?:TND|DTN|DT|د\.ت|dinars?)(?![a-z])',
  caseSensitive: false,
);
final _amountBefore = RegExp(
  r'(?:TND|DTN|DT|د\.ت)\s*' + _number,
  caseSensitive: false,
);
final _income = RegExp(
  r'cr[eé]dit[eé]|re[cç]u|versement|received|credited|إيداع|استلام|تحويل لفائدتك',
  caseSensitive: false,
);
// "de" only when a name follows, not "de 45,500 TND".
final _merchant = RegExp(
  r"(?:^|\s)(?:chez|aupr[eè]s de|at|from|to|vers|لدى|من طرف|de(?=\s+[^\d\s]))\s+"
  r"(.+?)(?=\s+(?:le|on|the|بتاريخ|يوم)\s|\s+-\s|[,;]|\.(?:\s|$)|$)",
  caseSensitive: false,
);
final _date = RegExp(r'\b(\d{1,2})[/.-](\d{1,2})[/.-](\d{4}|\d{2})\b');

/// Reads amount, direction, merchant and date from [text]. Null when no
/// amount in TND is found. The user still checks every field before saving.
ParsedSms? parseSms(String text) {
  final m = _amountAfter.firstMatch(text) ?? _amountBefore.firstMatch(text);
  if (m == null) return null;
  final millimes =
      int.parse(m[1]!.replaceAll(RegExp(r'\D'), '')) * 1000 +
      int.parse((m[2] ?? '').padRight(3, '0'));
  if (millimes <= 0) return null;
  final merchant = _merchant.firstMatch(text)?[1]?.trim();
  return ParsedSms(
    millimes: millimes,
    isIncome: _income.hasMatch(text),
    merchant: merchant == null || merchant.isEmpty ? null : merchant,
    date: parseDate(text),
  );
}

/// First valid dd/mm/yyyy (or dd.mm.yy, dd-mm-yyyy) date in [text].
DateTime? parseDate(String text) {
  for (final m in _date.allMatches(text)) {
    final d = int.parse(m[1]!), mo = int.parse(m[2]!);
    var y = int.parse(m[3]!);
    if (y < 100) y += 2000;
    final date = DateTime(y, mo, d);
    // DateTime rolls 31/02 over to March; reject it instead.
    if (date.day == d && date.month == mo) return date;
  }
  return null;
}
