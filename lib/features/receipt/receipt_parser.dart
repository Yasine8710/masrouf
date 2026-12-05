import 'dart:ui' show Rect;

import '../sms/sms_parser.dart';

/// Rebuilds printed rows from OCR lines: ML Kit often returns the label
/// column ("TOTAL TTC") and the price column ("13,450") as separate blocks.
// shortcut: rows are matched by vertical center, so a strongly tilted photo
// can split a row; upgrade to angle-aware grouping if users report it.
String receiptText(List<(Rect, String)> lines) {
  final sorted = [...lines]
    ..sort((a, b) => a.$1.center.dy.compareTo(b.$1.center.dy));
  final rows = <List<(Rect, String)>>[];
  for (final line in sorted) {
    final first = rows.isEmpty ? null : rows.last.first.$1;
    if (first != null &&
        (line.$1.center.dy - first.center.dy).abs() < first.height / 2) {
      rows.last.add(line);
    } else {
      rows.add([line]);
    }
  }
  return [
    for (final row in rows)
      (row..sort((a, b) => a.$1.left.compareTo(b.$1.left)))
          .map((l) => l.$2)
          .join(' '),
  ].join('\n');
}

// Receipt prices always show millimes: "13,450", "13.450", "1 234,500",
// "1.234,500". Dot-grouped thousands count only before a comma decimal.
final _amount = RegExp(
  r'(\d{1,3}(?:[  .]\d{3})+(?=,\d)|\d{1,3}(?:[  ]\d{3})+|\d+)'
  r'[.,](\d{1,3})(?!\d)',
);
final _totalLine = RegExp(r'\b(?:TOTAL|NET|PAYER)\b', caseSensitive: false);
// Cash handed over or change given back can exceed the total.
final _notTotal = RegExp(
  r'esp[eè]ces|rendu|monnaie|cash|change|re[cç]u|points?\b',
  caseSensitive: false,
);
final _notMerchant = RegExp(
  r'bienvenue|welcome|ticket|facture|re[cç]u|caisse|\bt[eé]l\b|fax|\bmf\b|'
  r'matricule|www|http|\bdate\b',
  caseSensitive: false,
);
final _letter = RegExp(r'\p{L}', unicode: true);
final _edges = RegExp(r'^[^\p{L}\d]+|[^\p{L}\d]+$', unicode: true);

/// Reads total, merchant and date from receipt OCR text. Null when no total
/// line is found. The total is the largest amount on a TOTAL / NET A PAYER
/// line, so "SOUS-TOTAL", "TOTAL HT" and "TOTAL TVA" lose to "TOTAL TTC".
/// The user still checks every field before saving.
ParsedSms? parseReceipt(String text) {
  final lines = [
    for (final l in text.split('\n'))
      if (l.trim().isNotEmpty) l.trim(),
  ];
  int? total;
  for (final line in lines) {
    if (!_totalLine.hasMatch(line) || _notTotal.hasMatch(line)) continue;
    for (final m in _amount.allMatches(line)) {
      final v =
          int.parse(m[1]!.replaceAll(RegExp(r'\D'), '')) * 1000 +
          int.parse(m[2]!.padRight(3, '0'));
      if (total == null || v > total) total = v;
    }
  }
  if (total == null || total <= 0) return null;
  return ParsedSms(
    millimes: total,
    isIncome: false,
    merchant: _merchant(lines),
    date: parseDate(text),
  );
}

/// The store name is printed first, above address, phone and tax id.
String? _merchant(List<String> lines) {
  for (final line in lines.take(5)) {
    final name = line.replaceAll(_edges, '');
    if (_letter.allMatches(name).length >= 3 && !_notMerchant.hasMatch(name)) {
      return name;
    }
  }
  return null;
}
