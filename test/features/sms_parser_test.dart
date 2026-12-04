import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/features/sms/sms_parser.dart';

// Illustrative messages shaped like Tunisian bank, D17 and Flouci SMS; not
// copies of real ones (docs/sms-capture.md). Replace with real samples.
void main() {
  test('bank card debit in French', () {
    final p = parseSms(
      'BIAT: Votre carte ****1234 a ete debitee de 45,500 TND chez '
      'CARREFOUR LA MARSA le 03/12/2026 a 14:22.',
    )!;
    expect(p.millimes, 45500);
    expect(p.isIncome, isFalse);
    expect(p.merchant, 'CARREFOUR LA MARSA');
    expect(p.date, DateTime(2026, 12, 3));
  });

  test('bank card debit in English, currency first', () {
    final p = parseSms(
      'Your card ending 1234 was debited TND 8.5 at SHELL LAC 2 on 01/12/26.',
    )!;
    expect(p.millimes, 8500);
    expect(p.merchant, 'SHELL LAC 2');
    expect(p.date, DateTime(2026, 12, 1));
  });

  test('D17 payment', () {
    final p = parseSms(
      'D17: Paiement de 12.000 DT chez MONOPRIX le 04/12/2026 a 09:15. '
      'Solde: 88,000 DT',
    )!;
    expect(p.millimes, 12000);
    expect(p.isIncome, isFalse);
    expect(p.merchant, 'MONOPRIX');
    expect(p.date, DateTime(2026, 12, 4));
  });

  test('Flouci money received is income', () {
    final p = parseSms(
      'Flouci: Vous avez reçu 50,000 TND de Ahmed B. le 05/12/2026',
    )!;
    expect(p.millimes, 50000);
    expect(p.isIncome, isTrue);
    expect(p.merchant, 'Ahmed B');
    expect(p.date, DateTime(2026, 12, 5));
  });

  test('Arabic debit', () {
    final p = parseSms(
      'تم خصم 30.000 د.ت من حسابك لدى OOREDOO بتاريخ 02/12/2026',
    )!;
    expect(p.millimes, 30000);
    expect(p.isIncome, isFalse);
    expect(p.merchant, 'OOREDOO');
    expect(p.date, DateTime(2026, 12, 2));
  });

  test('no merchant or date leaves them null', () {
    final p = parseSms('Retrait 100 DT')!;
    expect(p.millimes, 100000);
    expect(p.merchant, isNull);
    expect(p.date, isNull);
  });

  test('invalid date is ignored', () {
    expect(parseSms('Paiement 5 TND le 31/02/2026')!.date, isNull);
  });

  test('text without a TND amount is not parsed', () {
    expect(parseSms('Votre code de verification est 123456'), isNull);
    expect(parseSms('Paiement de 0 DT'), isNull);
  });

  test('thousands separators, without mistaking millimes for them', () {
    int? amount(String sms) => parseSms(sms)?.millimes;
    expect(amount('Paiement de 1.234,500 TND chez Monoprix'), 1234500);
    expect(amount('Debit 1,234.500 TND at Carrefour'), 1234500);
    expect(amount('Virement de 1 250,000 DT recu'), 1250000);
    expect(amount('Retrait 1 250 DT le 03/12/2026'), 1250000);
    expect(amount('Achat 12.000 DT chez Aziza'), 12000);
    expect(amount('Achat 45,500 TND chez Aziza'), 45500);
    expect(amount('TND 2.345,750 debit'), 2345750);
    // Digits are never separators; a no-break space is.
    expect(amount('Achat 1002000 DT'), 1002000000);
    expect(amount('Achat 1\u00a0250,000 DT'), 1250000);
  });
}
