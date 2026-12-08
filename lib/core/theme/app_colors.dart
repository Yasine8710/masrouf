import 'package:material_ui/material_ui.dart';

/// Lavender and white by day, deep navy by night. Every screen sits on a
/// soft lavender canvas with a white sheet rising over it; violet marks the
/// main card, the add button and the open tab. Green means money in, pink
/// money out, in tiles and charts alike. Colour on amounts still means
/// something: income green, near-limit amber, over red.
abstract final class AppColors {
  static const canvas = Color(0xFFF2F1F9); // screen ground, behind sheets
  static const ink = Color(0xFF24224A);
  static const paper = Color(0xFFFFFFFF);
  static const sunken = Color(0xFFF0EFF8); // inputs, tiles, bar tracks
  static const muted = Color(0xFF66638C); // secondary text, >= 4.5:1 on paper
  static const rule = Color(0xFFE7E5F2); // hairlines
  static const control = Color(0xFF8A87A8); // control outlines, >= 3:1

  // The main colour: buttons, the add button, the open tab, the hero card.
  static const violet = Color(0xFF5F58A8); // white on it is 6:1
  static const violetDeep = Color(0xFF4A4392); // card gradient end
  static const onViolet = Color(0xFFFFFFFF);
  static const onVioletMuted = Color(0xFFE4E2F7); // >= 4.5:1 on violet
  static const lavender = Color(0xFFE9E7F7); // open tab, chips

  // Money in and out, for tiles and charts (not for small text).
  static const leaf = Color(0xFFE6F1DA); // "left to spend" tile
  static const leafBar = Color(0xFF7DB547);
  static const leafDeep = Color(0xFF3F6F1E); // icons on leaf, 5:1
  static const pink = Color(0xFFEE5A86);
  static const pinkSoft = Color(0xFFFCE4EC);
  static const pinkDeep = Color(0xFFB2305A); // icons on pinkSoft, 5:1

  // Tile tints (light): icon colour on each is >= 3:1.
  static const mint = Color(0xFFDFF1EE);
  static const mintDeep = Color(0xFF2E6D65);
  static const sky = Color(0xFFE1ECF8);
  static const skyDeep = Color(0xFF3B659A);
  static const peach = Color(0xFFFBE8DD);
  static const peachDeep = Color(0xFF9A4E26);

  static const darkCanvas = Color(0xFF1C2140); // navy
  static const darkInk = Color(0xFFF0F1FA);
  static const darkPaper = Color(0xFF252B4E); // the sheet in dark mode
  static const darkSunken = Color(0xFF2F3660);
  static const darkMuted = Color(0xFFA6ABCC);
  static const darkRule = Color(0xFF353C66);
  static const darkControl = Color(0xFF7A80A8);
  static const darkViolet = Color(0xFF8F86F2); // navy on it is 5:1
  static const darkHero = Color(0xFF7462F0);
  static const darkHeroDeep = Color(0xFF5440D0);
  static const darkLavender = Color(0xFF3A3A78);
  static const darkLeaf = Color(0xFF263D2E);
  static const darkLeafBar = Color(0xFF8ED45A);
  static const darkPink = Color(0xFFF2557F);
  static const darkMint = Color(0xFF1F3B44);
  static const darkOnMint = Color(0xFF8FE0D2);
  static const darkSky = Color(0xFF22375A);
  static const darkOnSky = Color(0xFFA9CCFF);
  static const darkPeach = Color(0xFF4A2E35);
  static const darkOnPeach = Color(0xFFFFB8A0);
  static const darkOnLavender = Color(0xFFCFC9FF);

  static const income = Color(0xFF1E7A4C);
  static const warning = Color(0xFFA85A0C);
  static const error = Color(0xFFB3261E);
  static const darkIncome = Color(0xFF5FD39A);
  static const darkWarning = Color(0xFFF2B451);
  static const darkError = Color(0xFFFF8A80);
}

/// A soft tile colour and the colour drawn on it (icon, bar).
typedef Tint = ({Color fill, Color on});

/// The four tile tints, in order: mint, lavender, sky, peach.
abstract final class AppTints {
  static List<Tint> of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  static const light = <Tint>[
    (fill: AppColors.mint, on: AppColors.mintDeep),
    (fill: AppColors.lavender, on: AppColors.violet),
    (fill: AppColors.sky, on: AppColors.skyDeep),
    (fill: AppColors.peach, on: AppColors.peachDeep),
  ];

  static const dark = <Tint>[
    (fill: AppColors.darkMint, on: AppColors.darkOnMint),
    (fill: AppColors.darkLavender, on: AppColors.darkOnLavender),
    (fill: AppColors.darkSky, on: AppColors.darkOnSky),
    (fill: AppColors.darkPeach, on: AppColors.darkOnPeach),
  ];

  /// A stable tint for a key (a category id), so a category keeps its
  /// colour on every screen.
  static Tint forKey(BuildContext context, String key) {
    final tints = of(context);
    return tints[key.codeUnits.fold(0, (s, c) => s + c) % tints.length];
  }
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
