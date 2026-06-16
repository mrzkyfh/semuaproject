import 'package:flutter/material.dart';
import 'package:fluenta/core/theme/app_theme.dart';

class PrimaryButton extends StatefulWidget {
  final String text;
  final VoidCallback onPressed;
  final Color color;
  final Color shadowColor;
  final Color textColor;
  final bool isOutline;
  final bool enabled;

  const PrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = AppTheme.primaryBlue,
    this.shadowColor = AppTheme.primaryBlueShadow,
    this.textColor = Colors.white,
    this.isOutline = false,
    this.enabled = true,
  });

  const PrimaryButton.outline({
    super.key,
    required this.text,
    required this.onPressed,
    this.color = Colors.white,
    this.shadowColor = AppTheme.borderGray,
    this.textColor = AppTheme.primaryBlue,
    this.isOutline = true,
    this.enabled = true,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

class _PrimaryButtonState extends State<PrimaryButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = widget.enabled
        ? widget.color
        : AppTheme.borderGray.withValues(alpha: 0.8);
    final effectiveShadowColor = widget.enabled
        ? widget.shadowColor
        : AppTheme.borderGray;
    final effectiveTextColor =
        widget.enabled ? widget.textColor : AppTheme.textLight;

    return GestureDetector(
      onTapDown: widget.enabled
          ? (_) => setState(() => _isPressed = true)
          : null,
      onTapUp: (_) {
        if (!widget.enabled) return;
        setState(() => _isPressed = false);
        widget.onPressed();
      },
      onTapCancel: widget.enabled
          ? () => setState(() => _isPressed = false)
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        margin: EdgeInsets.only(top: _isPressed ? 4.0 : 0.0),
        decoration: BoxDecoration(
          color: effectiveColor,
          borderRadius: BorderRadius.circular(16),
          border: widget.isOutline
              ? Border.all(color: effectiveShadowColor, width: 2)
              : null,
          boxShadow: widget.isOutline
              ? []
              : [
                  BoxShadow(
                    color: effectiveShadowColor,
                    offset: Offset(0, _isPressed ? 0 : 4),
                  ),
                ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Text(
              widget.text.toUpperCase(),
              style: TextStyle(
                color: effectiveTextColor,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
