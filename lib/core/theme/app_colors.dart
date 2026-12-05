import 'package:material_ui/material_ui.dart';

/// Plum and white. Every screen is a deep plum header with a white sheet
/// rising over it; magenta marks the active thing (selected tab, main card),
/// a mint tile and a violet pill add warmth. Colour on money still means
/// something: income green, near-limit amber, over red.
abstract final class AppColors {
  static const plum = Color(0xFF1C0A1F); // header ground
  static const plumGlow = Color(0xFF4A1650); // soft light in the header
  static const plumTile = Color(0xFF2E1533); // quick-action tiles
  static const onPlum = Color(0xFFFFFFFF);
  static const onPlumMuted = Color(0xFFC9B6CC); // >= 4.5:1 on plum

  static const magenta = Color(0xFFE0338F); // icons, card, active tab
  static const magentaText = Color(
    0xFFC21D78,
  ); // magenta for text, 5:1 on white
  static const magentaDeep = Color(0xFF9E1F72); // card gradient end
  static const violet = Color(0xFF8B5CF6); // pills
  static const mint = Color(0xFFE2F5CF); // "little fund" tile
  static const onMint = Color(0xFF1F3A12);

  static const ink = Color(0xFF17121A);
  static const paper = Color(0xFFFFFFFF);
  static const sunken = Color(0xFFF5F2F6); // icon wells, inputs
  static const muted = Color(0xFF6D6573); // secondary text, >= 4.5:1 on paper
  static const rule = Color(0xFFEEEAF0); // hairlines
  static const control = Color(0xFF8E8594); // control outlines, >= 3:1

  static const darkPlum = Color(0xFF120714);
  static const darkInk = Color(0xFFF4EFF5);
  static const darkGround = Color(0xFF120714);
  static const darkPaper = Color(0xFF1C1520); // the sheet in dark mode
  static const darkSunken = Color(0xFF2A2230);
  static const darkMuted = Color(0xFFAEA3B3);
  static const darkRule = Color(0xFF2E2634);
  static const darkControl = Color(0xFF7E7484);
  static const darkMint = Color(0xFF2A3A22);
  static const darkOnMint = Color(0xFFD6F2BF);

  static const income = Color(0xFF1E7A4C);
  static const warning = Color(0xFFA85A0C);
  static const error = Color(0xFFB3261E);
  static const darkIncome = Color(0xFF5FD39A);
  static const darkWarning = Color(0xFFF2B451);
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
