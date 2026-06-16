import 'package:flutter/material.dart';

/// Colors matching the web version (styles.css)
class AppColors {
  // Main colors from web
  static const Color ink = Color(0xFF0F1B2D);
  static const Color muted = Color(0xFF64748B);
  static const Color line = Color(0xFFD9E2EF);
  static const Color panel = Color(0xFFFFFFFF);
  static const Color soft = Color(0xFFF5F8FC);
  static const Color blueSoft = Color(0xFFDBEAFE);
  static const Color blue = Color(0xFF3B82F6);
  static const Color green = Color(0xFF0B8A5B);
  static const Color greenSoft = Color(0xFFD8F3E6);
  static const Color dark = Color(0xFF080D18);
  static const Color amberSoft = Color(0xFFFFF0D7);
  static const Color violetSoft = Color(0xFFECE9FF);
  
  // Background colors
  static const Color background = Color(0xFFF8FAFC);
  static const Color sidebarBg = Color(0xFFF8FBFF);
  static const Color workspaceBg = Color(0xFFF8FBFF);
  static const Color searchBoxBg = Color(0xFFEEF5FF);
  static const Color chartBg = Color(0xFFEEF6FF);
  
  // Aliases for compatibility
  static const Color primary = ink;
  static const Color secondary = green;
  static const Color textPrimary = ink;
  static const Color textSecondary = muted;
  static const Color divider = line;
  static const Color inputBackground = searchBoxBg;
  static const Color chipBackground = Color(0xFFE7F0FF);
  static const Color error = Color(0xFFEF4444);
  static const Color success = green;
  static const Color warning = Color(0xFFF59E0B);
}
