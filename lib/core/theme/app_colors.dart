import 'package:material_ui/material_ui.dart';

/// Black and white: ink on white, soft greys for structure. Colour only
/// carries meaning: income (green), over budget (red), near limit (amber).
/// Expenses stay ink, so a screen full of spending does not shout.
abstract final class AppColors {
  static const ink = Color(0xFF141414);
  static const paper = Color(0xFFFFFFFF);
  static const sunken = Color(0xFFF4F4F4); // inputs, inset blocks
  static const muted = Color(0xFF6B6B6B); // secondary text, >= 4.5:1 on paper
  static const rule = Color(0xFFEAEAEA); // hairlines, card borders
  static const control = Color(0xFF8A8A8A); // control outlines, >= 3:1

  static const darkInk = Color(0xFFF2F2F2);
  static const darkGround = Color(0xFF0E0E0E);
  static const darkPaper = Color(0xFF1A1A1A);
  static const darkSunken = Color(0xFF242424);
  static const darkMuted = Color(0xFFA8A8A8);
  static const darkRule = Color(0xFF2C2C2C);
  static const darkControl = Color(0xFF7A7A7A);

  static const income = Color(0xFF0E7A55);
  static const warning = Color(0xFFB45309);
  static const error = Color(0xFFD12C2C);
  static const darkIncome = Color(0xFF34D399);
  static const darkWarning = Color(0xFFFBBF24);
  static const darkError = Color(0xFFFF8A80);
}

/// Meaning colours that Material's ColorScheme has no slot for.
@immutable
class MoneyColors extends ThemeExtension<MoneyColors> {
  const MoneyColors({
    required this.income,
    required this.expense,
    required this.warning,
  });

  final Color income;
  final Color expense;
  final Color warning;

  static const light = MoneyColors(
    income: AppColors.income,
    expense: AppColors.ink,
    warning: AppColors.warning,
  );
  static const dark = MoneyColors(
    income: AppColors.darkIncome,
    expense: AppColors.darkInk,
    warning: AppColors.darkWarning,
  );

  static MoneyColors of(BuildContext context) =>
      Theme.of(context).extension<MoneyColors>()!;

  @override
  MoneyColors copyWith({Color? income, Color? expense, Color? warning}) =>
      MoneyColors(
        income: income ?? this.income,
        expense: expense ?? this.expense,
        warning: warning ?? this.warning,
      );

  @override
  MoneyColors lerp(MoneyColors? other, double t) => other == null
      ? this
      : MoneyColors(
          income: Color.lerp(income, other.income, t)!,
          expense: Color.lerp(expense, other.expense, t)!,
          warning: Color.lerp(warning, other.warning, t)!,
        );
}
