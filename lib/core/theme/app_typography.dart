import 'package:material_ui/material_ui.dart';

/// Latin text is Archivo, Arabic is Tajawal (a little more line height).
/// Big money figures are Archivo in every language, since amounts are
/// Western digits everywhere.
abstract final class AppTypography {
  static String familyFor(Locale locale) =>
      locale.languageCode == 'ar' ? 'Tajawal' : 'Archivo';

  /// The headline amount: tight, tabular.
  static TextStyle figure(double size, Color color) => TextStyle(
    fontFamily: 'Archivo',
    fontFamilyFallback: const ['Tajawal'], // "د.ت" next to the digits
    fontSize: size,
    fontWeight: FontWeight.w600,
    height: 1,
    letterSpacing: -size * 0.025,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextTheme textTheme(Locale locale, Color color) {
    final ar = locale.languageCode == 'ar';
    TextStyle s(double size, FontWeight w, double h, {double tracking = 0}) =>
        TextStyle(
          fontFamily: familyFor(locale),
          fontSize: size,
          fontWeight: w,
          height: ar ? h + 0.15 : h,
          letterSpacing: ar ? 0 : tracking,
          color: color,
        );
    return TextTheme(
      displayLarge: s(40, FontWeight.w600, 1.1, tracking: -0.8),
      displayMedium: s(34, FontWeight.w600, 1.12, tracking: -0.6),
      displaySmall: s(28, FontWeight.w600, 1.15, tracking: -0.4),
      headlineMedium: s(24, FontWeight.w600, 1.2, tracking: -0.3),
      headlineSmall: s(22, FontWeight.w600, 1.22, tracking: -0.2),
      titleLarge: s(19, FontWeight.w600, 1.25, tracking: -0.2),
      titleMedium: s(16, FontWeight.w600, 1.3),
      titleSmall: s(14, FontWeight.w600, 1.3),
      bodyLarge: s(16, FontWeight.w400, 1.45),
      bodyMedium: s(14, FontWeight.w400, 1.45),
      bodySmall: s(12.5, FontWeight.w400, 1.4),
      labelLarge: s(15, FontWeight.w600, 1.2),
      labelMedium: s(13, FontWeight.w600, 1.2),
      labelSmall: s(11, FontWeight.w500, 1.2),
    );
  }
}
