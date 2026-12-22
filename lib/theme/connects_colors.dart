import 'package:flutter/material.dart';

/// Colour tokens from the CONNECTS mobile UI spec.
@immutable
class ConnectsColors extends ThemeExtension<ConnectsColors> {
  const ConnectsColors({
    required this.background,
    required this.surface,
    required this.raised,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.primary,
    required this.primaryText,
    required this.success,
    required this.warning,
    required this.danger,
    required this.caution,
    required this.accent,
    required this.drawer,
  });

  final Color background;
  final Color surface;
  final Color raised;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color primary;
  final Color primaryText;
  final Color success;
  final Color warning;
  final Color danger;
  final Color caution;
  final Color accent;
  final Color drawer;

  static const light = ConnectsColors(
    background: Color(0xFFF2F4F1),
    surface: Color(0xFFFFFFFF),
    raised: Color(0xFFF3F5F2),
    border: Color(0xFFD9E1DB),
    textPrimary: Color(0xFF1B2B23),
    textSecondary: Color(0xFF5F7A6B),
    textMuted: Color(0xFF8CA295),
    primary: Color(0xFF124DA3),
    primaryText: Color(0xFF124DA3),
    success: Color(0xFF1F9D55),
    warning: Color(0xFFF97316),
    danger: Color(0xFFE5383B),
    caution: Color(0xFFD49A00),
    accent: Color(0xFF9333EA),
    drawer: Color(0xFF261840),
  );

  static const dark = ConnectsColors(
    background: Color(0xFF0A0A0B),
    surface: Color(0xFF111113),
    raised: Color(0xFF18181B),
    border: Color(0xFF232327),
    textPrimary: Color(0xFFFAFAFA),
    textSecondary: Color(0xFFA1A1AA),
    textMuted: Color(0xFF71717A),
    primary: Color(0xFF1D4ED8),
    primaryText: Color(0xFF6B93F5),
    success: Color(0xFF22C55E),
    warning: Color(0xFFF97316),
    danger: Color(0xFFEF4444),
    caution: Color(0xFFFACC15),
    accent: Color(0xFFA855F7),
    drawer: Color(0xFF1A1030),
  );

  Color soften(Color color, [double alpha = 0.16]) =>
      color.withValues(alpha: alpha);

  @override
  ConnectsColors copyWith({
    Color? background,
    Color? surface,
    Color? raised,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? primary,
    Color? primaryText,
    Color? success,
    Color? warning,
    Color? danger,
    Color? caution,
    Color? accent,
    Color? drawer,
  }) {
    return ConnectsColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      raised: raised ?? this.raised,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      primary: primary ?? this.primary,
      primaryText: primaryText ?? this.primaryText,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      danger: danger ?? this.danger,
      caution: caution ?? this.caution,
      accent: accent ?? this.accent,
      drawer: drawer ?? this.drawer,
    );
  }

  @override
  ConnectsColors lerp(ThemeExtension<ConnectsColors>? other, double t) {
    if (other is! ConnectsColors) return this;
    return ConnectsColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      raised: Color.lerp(raised, other.raised, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryText: Color.lerp(primaryText, other.primaryText, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      caution: Color.lerp(caution, other.caution, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      drawer: Color.lerp(drawer, other.drawer, t)!,
    );
  }
}

extension ConnectsColorsContext on BuildContext {
  ConnectsColors get colors => Theme.of(this).extension<ConnectsColors>()!;
}
