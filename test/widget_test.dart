import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:masrouf/app.dart';
import 'package:masrouf/core/theme/app_colors.dart';
import 'package:masrouf/core/theme/app_theme.dart';
import 'package:masrouf/core/widgets/amount_text.dart';

void main() {
  const supported = [Locale('fr'), Locale('ar'), Locale('en')];

  test('locale follows the phone, falls back to French', () {
    expect(
      resolveLocale(const Locale('ar', 'TN'), supported).languageCode,
      'ar',
    );
    expect(
      resolveLocale(const Locale('en', 'US'), supported).languageCode,
      'en',
    );
    expect(resolveLocale(const Locale('de'), supported).languageCode, 'fr');
    expect(resolveLocale(null, supported).languageCode, 'fr');
  });

  testWidgets('app boots in French', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MasroufApp(locale: Locale('fr'))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Masrouf'), findsOneWidget);
  });

  testWidgets('Arabic is right-to-left with Tajawal', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MasroufApp(locale: Locale('ar'))),
    );
    await tester.pumpAndSettle();
    // "مصروف" is also the Arabic "Expense" label on the home card: the title
    // is the first one, in the header.
    final title = find.text('مصروف').first;
    expect(find.text('مصروف'), findsNWidgets(2));
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
    expect(tester.widget<Text>(title).style?.fontFamily, 'Tajawal');
  });

  testWidgets('AmountText colours income green, expense ink', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(const Locale('en')),
        home: const Column(
          children: [
            AmountText(5000, kind: AmountKind.income),
            AmountText(5000, kind: AmountKind.expense),
            AmountText(-2000),
          ],
        ),
      ),
    );
    Color? color(String s) => tester.widget<Text>(find.text(s)).style?.color;
    expect(color('+5 TND'), AppColors.income);
    expect(color('-5 TND'), AppColors.ink);
    expect(color('-2 TND'), AppColors.error);
  });

  test('light and dark themes both carry money colours', () {
    for (final t in [
      AppTheme.light(const Locale('fr')),
      AppTheme.dark(const Locale('fr')),
    ]) {
      expect(t.extension<MoneyColors>(), isNotNull);
    }
    expect(AppTheme.dark(const Locale('fr')).brightness, Brightness.dark);
  });
}
