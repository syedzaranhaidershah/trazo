import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// A rounded search bar following the Trazo design system.
///
/// Rounded 24-radius, `#F5F5F5` background, search-icon prefix.
///
/// ```dart
/// TrazoSearchBar(
///   hint: 'Search transactions…',
///   onChanged: (q) => _filter(q),
/// )
/// ```
class TrazoSearchBar extends StatelessWidget {
  /// Creates a Trazo search bar.
  const TrazoSearchBar({
    super.key,
    this.hint = 'Search…',
    this.controller,
    this.onChanged,
    this.onSubmitted,
  });

  /// Placeholder text.
  final String hint;

  /// Text editing controller.
  final TextEditingController? controller;

  /// Called as the user types.
  final ValueChanged<String>? onChanged;

  /// Called when the user presses the keyboard submit action.
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.textSecondary,
        ),
        prefixIcon: const Icon(Icons.search, color: AppColors.textSecondary),
        filled: true,
        fillColor: AppColors.scaffoldBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSearchBar),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSearchBar),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusSearchBar),
          borderSide: const BorderSide(
            color: AppColors.primaryGreen,
            width: 1.5,
          ),
        ),
      ),
    );
  }
}
