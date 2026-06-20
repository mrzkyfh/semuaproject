import 'package:flutter/material.dart';

/// Design token: Color palette for Fluenta.
///
/// Single source of truth for every color in the app. Screens and widgets
/// must reference these tokens instead of hardcoding hex values, so a brand
/// change is a one-file edit.
///
/// Naming follows intent, not appearance:
///  - `primary*`   — brand blue, used for primary actions & emphasis.
///  - `*Surface`   — tinted backgrounds (low-emphasis fills).
///  - semantic     — success / warning / danger / info convey state.
///  - `text*`      — foreground text by emphasis level.
///  - `border*`    — outlines & dividers.
class AppColors {
  AppColors._();

  // ── Brand: Primary (blue) ──────────────────────────────────────────────
  /// Main brand color — primary buttons, active states, links.
  static const Color primary = Color(0xFF2563EB); // blue-600
  /// Pressed/shadow variant for the 3D button effect.
  static const Color primaryDark = Color(0xFF1D4ED8); // blue-700
  /// Deeper accent — bottom borders, depth on filled cards.
  static const Color primaryDarker = Color(0xFF1E40AF); // blue-800
  /// Darkest — progress track on primary surfaces.
  static const Color primaryDarkest = Color(0xFF1E3A8A); // blue-900

  /// Low-emphasis primary tint — quick-access cards, chips.
  static const Color primarySurface = Color(0xFFEFF4FF);

  /// Stronger primary tint — selected option cards.
  static const Color primarySurfaceStrong = Color(0xFFDDF4FF);

  // ── Brand: Accents ─────────────────────────────────────────────────────
  /// Highlights, rewards, progress fill. ⚠️ Contrast on white is ~1.6:1 —
  /// only use as a fill behind dark text/icons, never as text on white.
  static const Color secondary = Color(0xFFFACC15); // yellow-400
  /// Streaks, energy, warmth — icon accents.
  static const Color accent = Color(0xFFFB923C); // orange-400

  // ── Semantic ───────────────────────────────────────────────────────────
  static const Color success = Color(0xFF22C55E); // green-500
  /// Pressed/shadow variant of [success] (3D buttons, depth).
  static const Color successDark = Color(0xFF16A34A); // green-600
  /// Tinted background for positive feedback (correct answer).
  static const Color successSurface = Color(0xFFD7FFB8);

  static const Color warning = Color(0xFFF59E0B); // amber-500

  static const Color danger = Color(0xFFFF4B4B);

  /// Pressed/shadow variant of [danger].
  static const Color dangerDark = Color(0xFFEA2B2B);

  /// Tinted background for negative feedback (wrong answer).
  static const Color dangerSurface = Color(0xFFFFD8D8);

  static const Color info = primary;

  // ── Neutrals: Surfaces & Backgrounds ───────────────────────────────────
  /// App scaffold background — a barely-blue off-white.
  static const Color background = Color(0xFFF8F9FF);

  /// Card / sheet / elevated surface.
  static const Color surface = Color(0xFFFFFFFF);

  /// Muted surface — input fields, inert placeholders.
  static const Color surfaceMuted = Color(0xFFF8FAFC);

  // ── Neutrals: Borders ──────────────────────────────────────────────────
  /// Default hairline border & divider.
  static const Color border = Color(0xFFE2E8F0); // slate-200
  /// Stronger border — inputs, the 3D button/card bottom edge.
  static const Color borderStrong = Color(0xFFD1D5DB); // gray-300

  // ── Neutrals: Text ─────────────────────────────────────────────────────
  /// Headings & primary body text.
  static const Color textPrimary = Color(0xFF1F2937); // gray-800
  /// Secondary/supporting text. ~4.6:1 on white — keep ≥ 12px.
  static const Color textSecondary = Color(0xFF64748B); // slate-500
  /// Text/icons on dark or colored surfaces.
  static const Color textInverse = Color(0xFFFFFFFF);
}
