import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class OptionCard extends StatelessWidget {
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool isWrong;
  final bool isDisabled;
  final VoidCallback onTap;

  const OptionCard({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTap,
    this.isCorrect = false,
    this.isWrong = false,
    this.isDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isCorrect
        ? const Color(0xFFD7FFB8)
        : isWrong
            ? const Color(0xFFFFD8D8)
            : isSelected
                ? const Color(0xFFDDF4FF)
                : Colors.white;
    final borderColor = isCorrect
        ? AppTheme.primaryGreen
        : isWrong
            ? AppTheme.dangerRed
            : isSelected
                ? AppTheme.secondaryBlue
                : AppTheme.borderGray;
    final textColor = isCorrect
        ? AppTheme.primaryGreen
        : isWrong
            ? AppTheme.dangerRed
            : isSelected
                ? AppTheme.secondaryBlue
                : isDisabled
                    ? AppTheme.textLight
                    : AppTheme.textMain;

    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: borderColor,
            width: 2,
          ),
          boxShadow: isSelected || isCorrect || isWrong || isDisabled
              ? []
              : [
                  const BoxShadow(
                    color: AppTheme.borderGray,
                    offset: Offset(0, 4),
                  ),
                ],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
