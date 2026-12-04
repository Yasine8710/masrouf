import 'package:material_ui/material_ui.dart';

import '../money.dart';
import '../theme/app_colors.dart';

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
      style: (style ?? DefaultTextStyle.of(context).style).copyWith(
        color: color,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}
