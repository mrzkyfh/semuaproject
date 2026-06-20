import 'package:flutter/material.dart';

/// Theme-aware surface & text colors that flip between light and dark.
///
/// Brand and semantic colors (primary, success, danger, …) live in
/// `AppColors` as compile-time constants — they stay the same across themes.
/// The colors here are the ones that MUST change with [Brightness], so they
/// are resolved at runtime from the active [ThemeData] via [BuildContext.colors].
///
/// Usage in a widget:
/// ```dart
/// final c = context.colors;
/// Container(color: c.surface, ...);
/// ```
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;

  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
  });

  static const light = AppPalette(
    background: Color(0xFFF8F9FF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFF8FAFC),
    border: Color(0xFFE2E8F0),
    borderStrong: Color(0xFFD1D5DB),
    textPrimary: Color(0xFF1F2937),
    textSecondary: Color(0xFF64748B),
  );

  static const dark = AppPalette(
    background: Color(0xFF0F172A), // slate-900
    surface: Color(0xFF1E293B), // slate-800
    surfaceMuted: Color(0xFF334155), // slate-700
    border: Color(0xFF334155),
    borderStrong: Color(0xFF475569), // slate-600
    textPrimary: Color(0xFFF1F5F9), // slate-100
    textSecondary: Color(0xFF94A3B8), // slate-400
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? border,
    Color? borderStrong,
    Color? textPrimary,
    Color? textSecondary,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
    );
  }
}

/// Resolves the active [AppPalette] for the current theme.
extension AppPaletteContext on BuildContext {
  AppPalette get colors =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
