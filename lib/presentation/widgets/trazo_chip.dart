import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// A pill-shaped category / filter chip following the Trazo design system.
///
/// **Selected** – primary-green background, white text.\
/// **Unselected** – accent-green background, primary-green text, green border.
///
/// ```dart
/// TrazoChip(
///   label: 'Food & Dining',
///   isSelected: true,
///   onTap: () {},
/// )
/// ```
class TrazoChip extends StatelessWidget {
  /// Creates a Trazo chip.
  const TrazoChip({
    required this.label,
    super.key,
    this.isSelected = false,
    this.onTap,
  });

  /// The text displayed inside the chip.
  final String label;

  /// Whether this chip is in the selected state.
  final bool isSelected;

  /// Called when the chip is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bgColor =
        isSelected ? AppColors.primaryGreen : AppColors.accentGreen;
    final fgColor =
        isSelected ? AppColors.textOnPrimary : AppColors.primaryGreen;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
          border: Border.all(
            color: AppColors.primaryGreen,
            width: isSelected ? 0 : 1,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodyMedium.copyWith(
            color: fgColor,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
