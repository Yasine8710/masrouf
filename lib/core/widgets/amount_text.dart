import 'package:material_ui/material_ui.dart';

import '../money.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum AmountKind { neutral, income, expense }

/// A money amount in the current language. Income shows "+" in green,
/// expense "-" in ink; a neutral amount below zero (e.g. safe to spend)
/// turns red. [millimes] is the positive size for income and expense.
class AmountText extends StatelessWidget {
  const AmountText(
    this.millimes, {
    super.key,
    this.kind = AmountKind.neutral,
    this.style,
  });

  final int millimes;
  final AmountKind kind;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final money = MoneyColors.of(context);
    final (value, color) = switch (kind) {
      AmountKind.income => (millimes.abs(), money.income),
      AmountKind.expense => (-millimes.abs(), money.expense),
      AmountKind.neutral => (
        millimes,
        millimes < 0 ? Theme.of(context).colorScheme.error : null,
      ),
    };
    return Text(
      formatAmount(value, lang, signed: kind == AmountKind.income),
      textDirection: TextDirection.ltr, // keeps the sign before the digits
      style: (style ?? DefaultTextStyle.of(context).style).copyWith(
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

/// The headline amount: the whole part big, millimes and currency smaller
/// and softer. Always laid out left to right, so the sign stays in front.
class BigAmount extends StatelessWidget {
  const BigAmount(
    this.millimes, {
    super.key,
    this.size = 52,
    this.color,
    this.softColor,
    this.negativeColor,
  });

  final int millimes;
  final double size;
  final Color? color;
  final Color? softColor;

  /// Below zero; defaults to the theme's error colour (made for the sheet).
  final Color? negativeColor;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final cs = Theme.of(context).colorScheme;
    final (whole, rest) = splitAmount(millimes, lang);
    final main = millimes < 0
        ? (negativeColor ?? cs.error)
        : (color ?? cs.onSurface);
    return Semantics(
      label: formatAmount(millimes, lang),
      excludeSemantics: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(text: whole, style: AppTypography.figure(size, main)),
                TextSpan(
                  text: rest,
                  style: AppTypography.figure(
                    size * 0.46,
                    softColor ?? cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
