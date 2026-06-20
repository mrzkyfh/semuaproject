import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_palette.dart';
import 'app_radius.dart';
import 'app_typography.dart';

/// Assembles Flutter's light & dark [ThemeData] from the design tokens.
///
/// Brand/semantic colors are compile-time constants in [AppColors]. The
/// surface/text colors that flip between themes live in [AppPalette], which is
/// registered as a [ThemeExtension] here and read via `context.colors`.
class AppTheme {
  static ThemeData get lightTheme => _build(Brightness.light, AppPalette.light);
  static ThemeData get darkTheme => _build(Brightness.dark, AppPalette.dark);

  static ThemeData _build(Brightness brightness, AppPalette palette) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: brightness,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        error: AppColors.danger,
        surface: palette.surface,
      ),
      extensions: [palette],
      textTheme: AppTypography.textTheme(palette.textPrimary),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceMuted,
        border: OutlineInputBorder(
          borderRadius: AppRadius.brCard,
          borderSide: BorderSide(color: palette.borderStrong, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.brCard,
          borderSide: BorderSide(color: palette.borderStrong, width: 2),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadius.brCard,
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        hintStyle: TextStyle(
          color: palette.textSecondary,
          fontWeight: FontWeight.bold,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 18,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.surface,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: palette.textSecondary),
      ),
      useMaterial3: true,
    );
  }
}
