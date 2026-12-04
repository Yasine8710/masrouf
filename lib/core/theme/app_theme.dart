import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// White surfaces, black actions, hairline cards, the platform font.
/// Core components are the Material ones styled here: FilledButton (main
/// action), OutlinedButton, TextButton, TextField, Card, SegmentedButton.
abstract final class AppTheme {
  static ThemeData light(Locale locale) => _build(locale, Brightness.light);

  static ThemeData dark(Locale locale) => _build(locale, Brightness.dark);

  static ThemeData _build(Locale locale, Brightness b) {
    final dark = b == Brightness.dark;
    final ink = dark ? AppColors.darkInk : AppColors.ink;
    final paper = dark ? AppColors.darkPaper : AppColors.paper;
    final ground = dark ? AppColors.darkGround : AppColors.paper;
    final sunken = dark ? AppColors.darkSunken : AppColors.sunken;
    final muted = dark ? AppColors.darkMuted : AppColors.muted;
    final rule = dark ? AppColors.darkRule : AppColors.rule;
    final control = dark ? AppColors.darkControl : AppColors.control;
    final onInk = dark ? AppColors.ink : AppColors.paper;
    final error = dark ? AppColors.darkError : AppColors.error;

    final cs = ColorScheme(
      brightness: b,
      primary: ink,
      onPrimary: onInk,
      primaryContainer: sunken,
      onPrimaryContainer: ink,
      secondary: ink,
      onSecondary: onInk,
      error: error,
      onError: onInk,
      surface: paper,
      onSurface: ink,
      onSurfaceVariant: muted,
      surfaceContainerHighest: sunken,
      surfaceContainerHigh: sunken,
      surfaceContainer: ground,
      surfaceContainerLow: ground,
      surfaceContainerLowest: paper,
      outline: control,
      outlineVariant: rule,
      inverseSurface: ink,
      onInverseSurface: onInk,
    );

    // Component themes take these styles as-is, so merge onto the platform
    // typography: a null family there would fall back to the engine font.
    final typo = Typography.material2021(platform: defaultTargetPlatform);
    final text = (dark ? typo.white : typo.black).merge(
      AppTypography.textTheme(locale, ink),
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
    );
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: BorderSide(color: c, width: w),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: b,
      colorScheme: cs,
      scaffoldBackgroundColor: ground,
      fontFamily: AppTypography.familyFor(locale),
      textTheme: text,
      extensions: [dark ? MoneyColors.dark : MoneyColors.light],
      dividerTheme: DividerThemeData(color: rule, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: ground,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: paper,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          side: BorderSide(color: rule),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: ink,
          foregroundColor: onInk,
          disabledBackgroundColor: sunken,
          disabledForegroundColor: muted,
          shape: shape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: ink,
          shape: shape,
          side: BorderSide(color: rule),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: ink,
          textStyle: text.labelLarge,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          foregroundColor: muted,
          selectedBackgroundColor: ink,
          selectedForegroundColor: onInk,
          side: BorderSide(color: rule),
          shape: shape,
          textStyle: text.labelMedium,
          minimumSize: const Size(0, 44),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: ink,
        linearTrackColor: sunken,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ink,
        contentTextStyle: text.bodyMedium?.copyWith(color: onInk),
        actionTextColor: onInk,
        shape: shape,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: rule,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: paper,
        hintStyle: text.bodyLarge?.copyWith(color: muted),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        border: border(rule),
        enabledBorder: border(rule),
        focusedBorder: border(ink, 1.5),
        errorBorder: border(error),
        focusedErrorBorder: border(error, 1.5),
      ),
    );
  }
}
