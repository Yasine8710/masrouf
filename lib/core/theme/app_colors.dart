import 'package:material_ui/material_ui.dart';

/// Near-black and green. The app is dark: a near-black canvas, charcoal
/// sheets and cards, one dark hero card. Green is the main accent (buttons,
/// the add button, the open tab, "left to spend"); green also means money
/// in, pink money out, in tiles and charts. Colour on amounts still means
/// something: income green, near-limit amber, over red. A light theme is
/// kept (neutral grey, deep green accent) for tests and later use.
abstract final class AppColors {
  static const canvas = Color(0xFFF2F3F1); // screen ground, behind sheets
  static const ink = Color(0xFF171A1D);
  static const paper = Color(0xFFFFFFFF);
  static const sunken = Color(0xFFF0F1EE); // inputs, tiles, bar tracks
  static const muted = Color(0xFF5E666D); // secondary text, >= 4.5:1 on paper
  static const rule = Color(0xFFE5E7E3); // hairlines
  static const control = Color(0xFF848C92); // control outlines, >= 3:1

  // The accent (light theme): buttons, the add button, the open tab.
  static const accent = Color(0xFF2E7D32); // white on it is 5:1
  static const accentDeep = Color(0xFF1B5E20);
  static const accentSoft = Color(0xFFE3F1DC); // open tab, chips

  // The hero card is dark in both themes, like a bank card.
  static const hero = Color(0xFF242A31);
  static const heroDeep = Color(0xFF111418);
  static const onHero = Color(0xFFFFFFFF);
  static const onHeroMuted = Color(0xFFB4BDC4); // >= 4.5:1 on hero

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

  static const darkCanvas = Color(0xFF07090B); // almost black
  static const darkInk = Color(0xFFF1F3F4);
  static const darkPaper = Color(0xFF111417); // the sheet in dark mode
  static const darkSunken = Color(0xFF1B1F24); // tiles, tracks, inputs
  static const darkMuted = Color(0xFF9AA3AA); // >= 4.5:1 on darkPaper
  static const darkRule = Color(0xFF252A30);
  static const darkControl = Color(0xFF6E777E);
  static const darkAccent = Color(0xFF9BE15D); // near-black on it is 13:1
  static const darkHero = Color(0xFF1E2329);
  static const darkHeroDeep = Color(0xFF0D0F12);
  static const darkAccentSoft = Color(0xFF1C2A16);
  static const darkOnAccentSoft = Color(0xFFB4EC86);
  static const darkLeaf = Color(0xFF14211A);
  static const darkLeafBar = Color(0xFF8ED45A);
  static const darkPink = Color(0xFFF2557F);
  static const darkMint = Color(0xFF112B28);
  static const darkOnMint = Color(0xFF7FE0CF);
  static const darkSky = Color(0xFF13233A);
  static const darkOnSky = Color(0xFF94C6F5);
  static const darkPeach = Color(0xFF2E1D18);
  static const darkOnPeach = Color(0xFFFFAE8F);

  static const income = Color(0xFF1E7A4C);
  static const warning = Color(0xFFA85A0C);
  static const error = Color(0xFFB3261E);
  static const darkIncome = Color(0xFF5FD39A);
  static const darkWarning = Color(0xFFF2B451);
  static const darkError = Color(0xFFFF8A80);
}

/// A soft tile colour and the colour drawn on it (icon, bar).
typedef Tint = ({Color fill, Color on});

/// The four tile tints, in order: mint, accentSoft, sky, peach.
abstract final class AppTints {
  static List<Tint> of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  static const light = <Tint>[
    (fill: AppColors.mint, on: AppColors.mintDeep),
    (fill: AppColors.accentSoft, on: AppColors.accent),
    (fill: AppColors.sky, on: AppColors.skyDeep),
    (fill: AppColors.peach, on: AppColors.peachDeep),
  ];

  static const dark = <Tint>[
    (fill: AppColors.darkMint, on: AppColors.darkOnMint),
    (fill: AppColors.darkAccentSoft, on: AppColors.darkOnAccentSoft),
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
