import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/core/money.dart';

void main() {
  // intl uses non-breaking spaces as group separators in French.
  String plain(String s) => s.replaceAll(RegExp(r'[  ]'), ' ');

  test('TND keeps up to 3 decimals and drops trailing zeros', () {
    expect(formatAmount(12500, 'en'), '12.5 TND');
    expect(formatAmount(12000, 'en'), '12 TND');
    expect(formatAmount(125, 'en'), '0.125 TND');
    expect(formatAmount(1234500, 'en'), '1,234.5 TND');
  });

  test('French uses comma decimals and space grouping', () {
    expect(plain(formatAmount(1234500, 'fr')), '1 234,5 TND');
  });

  test('Arabic uses Western digits and the dinar sign', () {
    final s = formatAmount(1234500, 'ar');
    expect(s, contains('د.ت'));
    expect(RegExp('[٠-٩]').hasMatch(s), isFalse);
    expect(RegExp('1.?234.5').hasMatch(s), isTrue);
  });

  test('sign: negative always, plus only when asked', () {
    expect(formatAmount(-3000, 'en'), '-3 TND');
    expect(formatAmount(3000, 'en', signed: true), '+3 TND');
    expect(formatAmount(0, 'en', signed: true), '0 TND');
  });

  test('parses typed amounts into millimes', () {
    expect(parseMillimes('12'), 12000);
    expect(parseMillimes('12.5'), 12500);
    expect(parseMillimes('12,125'), 12125);
    expect(parseMillimes(' 0.001 '), 1);
    expect(parseMillimes('0'), 0);
    for (final bad in ['', 'abc', '-3', '1.2345', '1,2,3', '1e3', '.5']) {
      expect(parseMillimes(bad), isNull, reason: bad);
    }
  });

  test('splitAmount cuts the whole part from millimes and currency', () {
    appCurrency = 'TND';
    expect(splitAmount(14250, 'en'), ('14', '.25 TND'));
    expect(splitAmount(4280500, 'en'), ('4,280', '.5 TND'));
    expect(splitAmount(12000, 'fr'), ('12', ' TND'));
    final (w, r) = splitAmount(-3200, 'fr');
    expect('$w$r', formatAmount(-3200, 'fr'));
    expect(w, '-3');
  });
}
