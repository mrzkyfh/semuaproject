import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Design token: Elevation / shadow presets.
///
/// Centralizes the soft, blue-tinted shadows used across cards so depth feels
/// consistent. Use the named getters instead of writing `BoxShadow(...)`
/// inline in widgets.
class AppShadows {
  AppShadows._();

  /// Subtle lift — stat cards, list tiles.
  static List<BoxShadow> get soft => [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.06),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];

  /// Pronounced lift — feature/hero cards.
  static List<BoxShadow> get elevated => [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.08),
      blurRadius: 24,
      offset: const Offset(0, 12),
    ),
  ];

  /// Top shadow for bottom-anchored surfaces (bottom nav bar).
  static List<BoxShadow> get bottomBar => [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.08),
      blurRadius: 20,
      offset: const Offset(0, -8),
    ),
  ];
}
