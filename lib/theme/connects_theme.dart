import 'package:flutter/material.dart';

import 'connects_colors.dart';

export '../widgets/connects_button.dart';
export '../widgets/connects_card.dart';
export '../widgets/connects_drawer.dart';
export '../widgets/connects_fields.dart';
export '../widgets/connects_filters.dart';
export '../widgets/connects_layout.dart';
export '../widgets/connects_scaffold.dart';
export '../widgets/connects_sheet.dart';
export '../widgets/connects_stat_card.dart';
export '../widgets/connects_stat_pill.dart';
export '../widgets/connects_status_chip.dart';
export '../widgets/connects_switch.dart';
export 'connects_colors.dart';

/// Light and dark themes for the CONNECTS prototype.
class ConnectsTheme {
  const ConnectsTheme._();

  static ThemeData get light => _build(ConnectsColors.light, Brightness.light);
  static ThemeData get dark => _build(ConnectsColors.dark, Brightness.dark);

  static ThemeData _build(ConnectsColors colors, Brightness brightness) {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: colors.primary,
          brightness: brightness,
        ).copyWith(
          primary: colors.primary,
          onPrimary: Colors.white,
          secondary: colors.accent,
          onSecondary: Colors.white,
          error: colors.danger,
          onError: Colors.white,
          surface: colors.surface,
          onSurface: colors.textPrimary,
        );

    const family = 'Plus Jakarta Sans';
    TextStyle style(
      double size,
      FontWeight weight,
      Color color, [
      double spacing = 0,
    ]) => TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: 1.35,
      letterSpacing: spacing,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: family,
      colorScheme: scheme,
      scaffoldBackgroundColor: colors.background,
      extensions: [colors],
      splashColor: colors.primary.withValues(alpha: 0.08),
      highlightColor: colors.primary.withValues(alpha: 0.04),
      dividerColor: colors.border,
      textTheme: TextTheme(
        displaySmall: style(28, FontWeight.w600, colors.textPrimary, -0.6),
        headlineSmall: style(20, FontWeight.w600, colors.textPrimary, -0.4),
        titleLarge: style(16, FontWeight.w600, colors.textPrimary, -0.2),
        titleMedium: style(14, FontWeight.w600, colors.textPrimary, -0.1),
        titleSmall: style(12, FontWeight.w600, colors.textPrimary),
        bodyLarge: style(14, FontWeight.w400, colors.textPrimary),
        bodyMedium: style(14, FontWeight.w500, colors.textPrimary),
        bodySmall: style(12, FontWeight.w400, colors.textSecondary),
        labelLarge: style(13, FontWeight.w600, colors.textPrimary),
        labelMedium: style(12, FontWeight.w600, colors.textSecondary),
        labelSmall: style(11, FontWeight.w600, colors.textSecondary),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: style(17, FontWeight.w600, colors.textPrimary, -0.3),
        iconTheme: IconThemeData(color: colors.textPrimary, size: 22),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      datePickerTheme: DatePickerThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      dialogTheme: DialogThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        focusElevation: 3,
        hoverElevation: 4,
        highlightElevation: 4,
        extendedTextStyle: style(13, FontWeight.w600, Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    );
  }
}
