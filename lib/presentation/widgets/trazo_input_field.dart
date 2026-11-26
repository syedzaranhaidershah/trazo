import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// A styled text input field following the Trazo design system.
///
/// Outlined with 12-radius corners; border is grey at rest and green when
/// focused. The label floats above the field on focus / when filled.
///
/// ```dart
/// TrazoInputField(
///   label: 'Amount',
///   prefixText: 'Rs. ',
///   keyboardType: TextInputType.number,
///   controller: _amountController,
/// )
/// ```
class TrazoInputField extends StatelessWidget {
  /// Creates a Trazo input field.
  const TrazoInputField({
    super.key,
    this.label,
    this.hint,
    this.controller,
    this.keyboardType,
    this.prefixText,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.obscureText = false,
    this.maxLines = 1,
    this.enabled = true,
  });

  /// Floating label text.
  final String? label;

  /// Placeholder hint text.
  final String? hint;

  /// Text editing controller.
  final TextEditingController? controller;

  /// Keyboard type (e.g. [TextInputType.number]).
  final TextInputType? keyboardType;

  /// Static prefix string (e.g. `'Rs. '`).
  final String? prefixText;

  /// Icon displayed before the input area.
  final IconData? prefixIcon;

  /// Icon displayed after the input area.
  final IconData? suffixIcon;

  /// Validator for [Form] integration.
  final String? Function(String?)? validator;

  /// Called whenever the input text changes.
  final ValueChanged<String>? onChanged;

  /// Whether the text is obscured (passwords / PINs).
  final bool obscureText;

  /// Maximum number of visible lines.
  final int maxLines;

  /// Whether the field is enabled.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLines: maxLines,
      enabled: enabled,
      validator: validator,
      onChanged: onChanged,
      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixText: prefixText,
        prefixIcon: prefixIcon != null ? Icon(prefixIcon) : null,
        suffixIcon: suffixIcon != null ? Icon(suffixIcon) : null,
        labelStyle: AppTextStyles.bodyMedium,
        hintStyle: AppTextStyles.bodyMedium.copyWith(
          color: AppColors.textSecondary.withAlpha(150),
        ),
        floatingLabelStyle: AppTextStyles.bodySmall.copyWith(
          color: AppColors.primaryGreen,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.lg,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
          borderSide: const BorderSide(
            color: AppColors.primaryGreen,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusInput),
          borderSide: BorderSide(color: AppColors.border.withAlpha(100)),
        ),
      ),
    );
  }
}
