import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design token: Type scale for Fluenta.
///
/// Body/heading font is Nunito (friendly, rounded — fits an education brand).
///
/// These styles are **color-agnostic on purpose**: text color is supplied by
/// the active theme's [TextTheme] (so it flips automatically in dark mode).
/// When a specific color is needed (e.g. on a colored surface), apply it with
/// `.copyWith(color: ...)` — prefer `context.colors.*` for theme-aware colors.
///
/// Scale (size / weight):
///  display 32/700 · headline 24/700 · titleLg 20/700 · titleMd 18/700
///  body 16/400 · bodySm 14/400 · label 12/500
class AppTypography {
  AppTypography._();

  static TextStyle get display => GoogleFonts.nunito(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static TextStyle get headline => GoogleFonts.nunito(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static TextStyle get titleLg => GoogleFonts.nunito(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static TextStyle get titleMd => GoogleFonts.nunito(
    fontSize: 18,
    fontWeight: FontWeight.bold,
    height: 1.3,
  );

  static TextStyle get body => GoogleFonts.nunito(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static TextStyle get bodySm => GoogleFonts.nunito(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static TextStyle get label => GoogleFonts.nunito(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.5,
  );

  /// Uppercase call-to-action label used inside buttons (color set by caller).
  static TextStyle get button => GoogleFonts.nunito(
    fontSize: 16,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.2,
  );

  /// Builds the Material [TextTheme] with [color] as the default text color
  /// for the active brightness. Muted text is set explicitly at call sites
  /// via `context.colors.textSecondary`.
  static TextTheme textTheme(Color color) {
    return GoogleFonts.nunitoTextTheme()
        .apply(bodyColor: color, displayColor: color)
        .copyWith(
          displaySmall: display.copyWith(color: color),
          headlineMedium: headline.copyWith(color: color),
          titleLarge: titleLg.copyWith(color: color),
          titleMedium: titleMd.copyWith(color: color),
          bodyLarge: body.copyWith(color: color),
          bodyMedium: bodySm.copyWith(color: color),
          labelSmall: label.copyWith(color: color),
        );
  }
}
