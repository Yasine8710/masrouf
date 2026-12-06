import 'package:material_ui/material_ui.dart';

/// Soft canvas, white sheets, one dark slate card. Every screen sits on a
/// light warm-grey canvas with a white sheet rising over it; the home
/// screen's main figure lives on a dark slate card with a gold accent. Gold
/// marks the add button and progress; sage, sky and blush tint tiles and
/// icon wells. Colour on money still means something: income green,
/// near-limit amber, over red.
abstract final class AppColors {
  static const canvas = Color(0xFFF4F4F0); // screen ground, behind sheets
  static const ink = Color(0xFF1F262B);
  static const paper = Color(0xFFFFFFFF);
  static const sunken = Color(0xFFF0F1EC); // icon wells, inputs, tiles
  static const muted = Color(0xFF5F686E); // secondary text, >= 4.5:1 on paper
  static const rule = Color(0xFFE6E8E3); // hairlines
  static const control = Color(0xFF868E93); // control outlines, >= 3:1

  // The hero card.
  static const slate = Color(0xFF343F46);
  static const slateDeep = Color(0xFF242C31); // card gradient end
  static const onSlate = Color(0xFFFFFFFF);
  static const onSlateMuted = Color(0xFFBAC4CA); // >= 4.5:1 on slate

  // Warm accent: the add button, progress, the hero card's light.
  static const gold = Color(0xFFF5C33B); // fill; ink on it is 9:1
  static const goldDeep = Color(0xFFD9A10B); // bars on light grounds
  static const onGold = ink;

  // Tile tints (light): ink text on each is >= 7:1.
  static const sage = Color(0xFFDCE9E2);
  static const sageBadge = Color(0xFF3F7A66);
  static const sky = Color(0xFFB4D2E4);
  static const skyBadge = Color(0xFF3F6F8E);
  static const blush = Color(0xFFEFE5EA);
  static const blushBadge = Color(0xFF85627A);
  static const sand = Color(0xFFF6EBCF);
  static const sandBadge = Color(0xFF8A6400);

  static const darkCanvas = Color(0xFF111417);
  static const darkInk = Color(0xFFEEF1F2);
  static const darkPaper = Color(0xFF1A1F23); // the sheet in dark mode
  static const darkSunken = Color(0xFF252B30);
  static const darkMuted = Color(0xFFA6AFB5);
  static const darkRule = Color(0xFF2C3338);
  static const darkControl = Color(0xFF768086);
  static const darkSlate = Color(0xFF2C363D);
  static const darkSage = Color(0xFF203029);
  static const darkOnSage = Color(0xFFCDE6D9);
  static const darkSky = Color(0xFF1E2E39);
  static const darkOnSky = Color(0xFFD0E4F1);
  static const darkBlush = Color(0xFF30252C);
  static const darkOnBlush = Color(0xFFF0DCE8);
  static const darkSand = Color(0xFF332B17);
  static const darkOnSand = Color(0xFFF5E2B0);

  static const income = Color(0xFF1E7A4C);
  static const warning = Color(0xFFA85A0C);
  static const error = Color(0xFFB3261E);
  static const darkIncome = Color(0xFF5FD39A);
  static const darkWarning = Color(0xFFF2B451);
  static const darkError = Color(0xFFFF8A80);
}

/// A soft tile colour and the colour drawn on it (icon, text).
typedef Tint = ({Color fill, Color on});

/// The four tile tints, in order: sage, sky, blush, sand.
abstract final class AppTints {
  static List<Tint> of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  static const light = <Tint>[
    (fill: AppColors.sage, on: AppColors.sageBadge),
    (fill: AppColors.sky, on: AppColors.skyBadge),
    (fill: AppColors.blush, on: AppColors.blushBadge),
    (fill: AppColors.sand, on: AppColors.sandBadge),
  ];

  static const dark = <Tint>[
    (fill: AppColors.darkSage, on: AppColors.darkOnSage),
    (fill: AppColors.darkSky, on: AppColors.darkOnSky),
    (fill: AppColors.darkBlush, on: AppColors.darkOnBlush),
    (fill: AppColors.darkSand, on: AppColors.darkOnSand),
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
