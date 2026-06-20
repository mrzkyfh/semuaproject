import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_typography.dart';

/// Lightweight, consistent snackbar helpers used across the app.
class AppFeedback {
  AppFeedback._();

  /// Honest placeholder for actions whose feature isn't built yet.
  static void comingSoon(BuildContext context, String feature) {
    _show(context, '$feature segera hadir');
  }

  /// Confirmation toast for a completed action.
  static void success(BuildContext context, String message) {
    _show(context, message, color: AppColors.success);
  }

  /// Error toast for a failed action.
  static void error(BuildContext context, String message) {
    _show(context, message, color: AppColors.danger);
  }

  static void _show(BuildContext context, String message, {Color? color}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: AppTypography.bodySm.copyWith(color: AppColors.textInverse),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: color ?? AppColors.textPrimary,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.brMd),
        ),
      );
  }
}
