import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Every screen: a lavender canvas (navy in dark mode) with the app bar on
/// it, and a white sheet with rounded top corners for the content
/// ([Sheet]). Violet buttons, a violet rounded-square add button, violet
/// progress, Archivo / Tajawal.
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
    // Main actions: violet; in dark mode a lighter violet with navy on it.
    final action = dark ? AppColors.darkViolet : AppColors.violet;
    final onAction = dark ? AppColors.darkCanvas : AppColors.onViolet;
    final lavender = dark ? AppColors.darkLavender : AppColors.lavender;
    final onLavender = dark ? AppColors.darkOnLavender : AppColors.violet;
    final pink = dark ? AppColors.darkPink : AppColors.pink;
    final snack = dark ? AppColors.darkSunken : AppColors.ink;

    final cs = ColorScheme(
      brightness: b,
      primary: action,
      onPrimary: onAction,
      primaryContainer: lavender,
      onPrimaryContainer: onLavender,
      secondary: pink,
      onSecondary: AppColors.paper,
      tertiary: dark ? AppColors.darkLeafBar : AppColors.leafDeep,
      onTertiary: dark ? AppColors.darkCanvas : AppColors.paper,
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
      inverseSurface: snack,
      onInverseSurface: AppColors.darkInk,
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
      // The add button: a violet rounded square, as in the nav.
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: action,
        foregroundColor: onAction,
        elevation: 2,
        highlightElevation: 4,
        extendedTextStyle: text.labelLarge,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md + 2),
        ),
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
        backgroundColor: lavender,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        labelStyle: text.labelMedium?.copyWith(color: onLavender),
        iconTheme: IconThemeData(color: onLavender, size: 18),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: ink,
        subtitleTextStyle: text.bodySmall?.copyWith(color: muted, fontSize: 13),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: action,
        linearTrackColor: lavender,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: snack,
        contentTextStyle: text.bodyMedium?.copyWith(color: AppColors.darkInk),
        actionTextColor: AppColors.darkOnLavender,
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
