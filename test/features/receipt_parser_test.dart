import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/receipt/receipt_parser.dart';

// Illustrative OCR output shaped like Tunisian supermarket, cafe and
// pharmacy receipts; not copies of real ones. Replace with real samples.
void main() {
  test('supermarket ticket: TOTAL TTC beats sous-total, HT and cash', () {
    final p = parseReceipt('''
*** MONOPRIX LA MARSA ***
Av. Habib Bourguiba 2078 La Marsa
Tel: 71 123 456
MF: 1234567/A/M/000
Ticket N° 004512   Caisse 03
Date: 04/12/2026 14:22
LAIT DELICE 1L       2 x 1,350   2,700
PAIN DE MIE                      1,950
EAU SAFIA 1.5L                   0,650
YAOURT VITALAIT                  0,450
SOUS-TOTAL                       5,750
TOTAL HT                         4,832
TVA 19%                          0,918
TIMBRE FISCAL                    1,000
TOTAL TTC                        6,750
ESPECES                         10,000
RENDU                            3,250
Merci de votre visite
''')!;
    expect(p.millimes, 6750);
    expect(p.isIncome, isFalse);
    expect(p.merchant, 'MONOPRIX LA MARSA');
    expect(p.date, DateTime(2026, 12, 4));
  });

  test('NET A PAYER with DT suffix and dot millimes', () {
    final p = parseReceipt('''
Bienvenue chez
CAFE EL ALI
Rue Jamaa Ezzitouna, Tunis
2 CAPUCIN            7.000
1 EAU MINERALE       1.500
NET A PAYER :        8.500 DT
Le 01-12-26 09:41
''')!;
    expect(p.millimes, 8500);
    expect(p.merchant, 'CAFE EL ALI');
    expect(p.date, DateTime(2026, 12, 1));
  });

  test('thousands with space or dot grouping', () {
    expect(parseReceipt('MYTEK\nTOTAL 1 234,500 TND')!.millimes, 1234500);
    expect(parseReceipt('MYTEK\nTOTAL TTC 1.234,500')!.millimes, 1234500);
  });

  test('pharmacy: total in TND first, no date', () {
    final p = parseReceipt('''
PHARMACIE BEN SALAH
Montant reçu 50,000
Total TND 23,400
''')!;
    expect(p.millimes, 23400);
    expect(p.merchant, 'PHARMACIE BEN SALAH');
    expect(p.date, isNull);
  });

  test('no total line gives null', () {
    expect(parseReceipt('CARREFOUR\nPAIN 0,200\nLAIT 1,350'), isNull);
    expect(parseReceipt(''), isNull);
  });

  test('receiptText joins label and price columns into rows', () {
    final text = receiptText([
      (const Rect.fromLTWH(300, 102, 80, 20), '6,750'),
      (const Rect.fromLTWH(10, 100, 120, 20), 'TOTAL TTC'),
      (const Rect.fromLTWH(10, 10, 200, 24), 'MONOPRIX'),
      (const Rect.fromLTWH(10, 70, 120, 20), 'SOUS-TOTAL'),
      (const Rect.fromLTWH(300, 69, 80, 20), '5,750'),
    ]);
    expect(text, 'MONOPRIX\nSOUS-TOTAL 5,750\nTOTAL TTC 6,750');
    expect(parseReceipt(text)!.millimes, 6750);
  });
}
