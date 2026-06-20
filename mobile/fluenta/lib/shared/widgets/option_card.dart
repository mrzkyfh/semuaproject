import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_palette.dart';
import '../../core/theme/app_radius.dart';
import '../../core/theme/app_typography.dart';

class OptionCard extends StatelessWidget {
  final String text;
  final bool isSelected;
  final VoidCallback onTap;

  const OptionCard({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: isSelected,
      label: text,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primarySurfaceStrong : c.surface,
            borderRadius: AppRadius.brCard,
            border: Border.all(
              color: isSelected ? AppColors.primary : c.borderStrong,
              width: 2,
            ),
            boxShadow: isSelected
                ? []
                : [
                    BoxShadow(
                      color: c.borderStrong,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Center(
            child: Text(
              text,
              style: AppTypography.titleMd.copyWith(
                color: isSelected ? AppColors.primary : c.textPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
