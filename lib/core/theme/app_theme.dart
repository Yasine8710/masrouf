import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Every screen: a light canvas (the scaffold ground, app bar on it in ink)
/// and a white sheet with rounded top corners for the content ([Sheet]).
/// Ink filled buttons, a gold round add button, gold progress,
/// Archivo / Tajawal.
abstract final class AppTheme {
  static ThemeData light(Locale locale) => _build(locale, Brightness.light);

  static ThemeData dark(Locale locale) => _build(locale, Brightness.dark);

  static ThemeData _build(Locale locale, Brightness b) {
    final dark = b == Brightness.dark;
    final ink = dark ? AppColors.darkInk : AppColors.ink;
    final paper = dark ? AppColors.darkPaper : AppColors.paper;
    final canvas = dark ? AppColors.darkCanvas : AppColors.canvas;
    final sunken = dark ? AppColors.darkSunken : AppColors.sunken;
    final muted = dark ? AppColors.darkMuted : AppColors.muted;
    final rule = dark ? AppColors.darkRule : AppColors.rule;
    final control = dark ? AppColors.darkControl : AppColors.control;
    final error = dark ? AppColors.darkError : AppColors.error;
    // Main actions: ink on white; in dark mode the action turns light.
    final action = dark ? AppColors.darkInk : AppColors.ink;
    final onAction = dark ? AppColors.darkCanvas : AppColors.paper;
    final slate = dark ? AppColors.darkSlate : AppColors.slate;

    final cs = ColorScheme(
      brightness: b,
      primary: action,
      onPrimary: onAction,
      primaryContainer: sunken,
      onPrimaryContainer: ink,
      secondary: AppColors.gold,
      onSecondary: AppColors.onGold,
      tertiary: slate,
      onTertiary: AppColors.onSlate,
      error: error,
      onError: dark ? AppColors.darkCanvas : AppColors.paper,
      surface: paper,
      onSurface: ink,
      onSurfaceVariant: muted,
      surfaceContainerHighest: sunken,
      surfaceContainerHigh: sunken,
      surfaceContainer: paper,
      surfaceContainerLow: paper,
      surfaceContainerLowest: paper,
      outline: control,
      outlineVariant: rule,
      inverseSurface: slate,
      onInverseSurface: AppColors.onSlate,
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
      // The canvas shows above the sheet: that is the header.
      scaffoldBackgroundColor: canvas,
      fontFamily: AppTypography.familyFor(locale),
      textTheme: text,
      extensions: [dark ? MoneyColors.dark : MoneyColors.light],
      dividerTheme: DividerThemeData(color: rule, thickness: 1, space: 1),
      appBarTheme: AppBarTheme(
        backgroundColor: canvas,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        systemOverlayStyle: dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        toolbarHeight: 64,
        titleTextStyle: text.headlineSmall?.copyWith(color: ink),
        iconTheme: IconThemeData(color: ink),
        actionsIconTheme: IconThemeData(color: ink),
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
      // The add button: a gold circle, as in the nav.
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: AppColors.gold,
        foregroundColor: AppColors.onGold,
        elevation: 2,
        highlightElevation: 4,
        extendedTextStyle: text.labelLarge,
        shape: const CircleBorder(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          backgroundColor: action,
          foregroundColor: onAction,
          disabledBackgroundColor: sunken,
          disabledForegroundColor: muted,
          shape: const StadiumBorder(),
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          foregroundColor: ink,
          shape: const StadiumBorder(),
          side: BorderSide(color: rule),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: muted,
          textStyle: text.labelMedium,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          foregroundColor: muted,
          selectedBackgroundColor: action,
          selectedForegroundColor: onAction,
          side: BorderSide(color: rule),
          shape: const StadiumBorder(),
          textStyle: text.labelMedium,
          minimumSize: const Size(0, 44),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: sunken,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: text.labelMedium?.copyWith(color: ink),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: ink,
        subtitleTextStyle: text.bodySmall?.copyWith(color: muted, fontSize: 13),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: dark ? AppColors.gold : AppColors.goldDeep,
        linearTrackColor: dark ? AppColors.darkSunken : AppColors.rule,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: slate,
        contentTextStyle: text.bodyMedium?.copyWith(color: AppColors.onSlate),
        actionTextColor: AppColors.gold,
        shape: shape,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: rule,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: paper,
        surfaceTintColor: Colors.transparent,
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: paper,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: sunken,
        hintStyle: text.bodyLarge?.copyWith(color: muted),
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md + 2,
        ),
        border: border(Colors.transparent),
        enabledBorder: border(Colors.transparent),
        focusedBorder: border(action, 1.5),
        errorBorder: border(error),
        focusedErrorBorder: border(error, 1.5),
      ),
    );
  }
}
