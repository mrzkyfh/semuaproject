import 'package:flutter/material.dart';
import 'package:fluenta/core/theme/app_colors.dart';
import 'package:fluenta/core/theme/app_palette.dart';
import 'package:fluenta/core/theme/app_radius.dart';
import 'package:fluenta/core/theme/app_typography.dart';

/// The app's single primary button — a chunky "3D" press button.
///
/// States:
///  - **default**  — filled, with a colored bottom shadow.
///  - **pressed**  — slides down onto its shadow (tactile feedback).
///  - **disabled** — pass `onPressed: null`; muted, no shadow, no tap.
///  - **loading**  — pass `isLoading: true`; shows a spinner, ignores taps.
///  - **outline**  — use [PrimaryButton.outline] for a low-emphasis variant.
///
/// This is the only button widget for primary actions. Don't reach for a raw
/// [ElevatedButton] — use this so press feel, radius, and type stay uniform.
class PrimaryButton extends StatefulWidget {
  final String text;

  /// Tap handler. Pass `null` to render the disabled state.
  final VoidCallback? onPressed;
  final Color color;
  final Color shadowColor;
  final Color textColor;
  final bool isOutline;

  /// When true, shows a spinner and ignores taps.
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = AppColors.primary,
    this.shadowColor = AppColors.primaryDark,
    this.textColor = AppColors.textInverse,
    this.isOutline = false,
    this.isLoading = false,
  });

  const PrimaryButton.outline({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = AppColors.surface,
    this.shadowColor = AppColors.borderStrong,
    this.textColor = AppColors.primary,
    this.isOutline = true,
    this.isLoading = false,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _isPressed = false;

  /// Disabled when there's no handler or while loading.
  bool get _isInteractive => widget.onPressed != null && !widget.isLoading;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bool disabled = !_isInteractive && !widget.isLoading;

    // Resolve theme-aware surfaces, honoring callers that override the
    // const defaults (the defaults track the light palette).
    final Color baseColor = widget.color == AppColors.surface
        ? c.surface
        : widget.color;
    final Color baseShadow = widget.shadowColor == AppColors.borderStrong
        ? c.borderStrong
        : widget.shadowColor;

    // Muted palette for the disabled state.
    final Color bgColor = disabled
        ? (widget.isOutline ? c.surface : c.borderStrong)
        : baseColor;
    final Color shadow = disabled ? c.border : baseShadow;
    final Color fgColor = disabled ? c.textSecondary : widget.textColor;

    return Semantics(
      button: true,
      enabled: _isInteractive,
      label: widget.text,
      child: GestureDetector(
      onTapDown: _isInteractive
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: _isInteractive
          ? (_) {
              setState(() => _isPressed = false);
              widget.onPressed!();
            }
          : null,
      onTapCancel: _isInteractive
          ? () => setState(() => _isPressed = false)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        margin: EdgeInsets.only(top: _isPressed ? 4.0 : 0.0),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.brCard,
          border: widget.isOutline ? Border.all(color: shadow, width: 2) : null,
          boxShadow: widget.isOutline
              ? []
              : [
                  BoxShadow(
                    color: shadow,
                    offset: Offset(0, _isPressed ? 0 : 4),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: widget.isLoading
                ? SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(fgColor),
                    ),
                  )
                : Text(
                    widget.text.toUpperCase(),
                    style: AppTypography.button.copyWith(color: fgColor),
                  ),
          ),
        ),
      ),
      ),
    );
  }
}
