import 'package:flutter_test/flutter_test.dart';
import 'package:masrouf/core/money.dart';

void main() {
  // intl uses non-breaking spaces as group separators in French.
  String plain(String s) => s.replaceAll(RegExp(r'[  ]'), ' ');

  test('TND keeps up to 3 decimals and drops trailing zeros', () {
    expect(formatAmount(12.5, 'en'), '12.5 TND');
    expect(formatAmount(12, 'en'), '12 TND');
    expect(formatAmount(0.125, 'en'), '0.125 TND');
    expect(formatAmount(1234.5, 'en'), '1,234.5 TND');
  });

  test('French uses comma decimals and space grouping', () {
    expect(plain(formatAmount(1234.5, 'fr')), '1 234,5 TND');
  });

  test('Arabic uses Western digits and the dinar sign', () {
    final s = formatAmount(1234.5, 'ar');
    expect(s, contains('د.ت'));
    expect(RegExp('[٠-٩]').hasMatch(s), isFalse);
    expect(RegExp('1.?234.5').hasMatch(s), isTrue);
  });

  test('sign: negative always, plus only when asked', () {
    expect(formatAmount(-3, 'en'), '-3 TND');
    expect(formatAmount(3, 'en', signed: true), '+3 TND');
    expect(formatAmount(0, 'en', signed: true), '0 TND');
  });
}
