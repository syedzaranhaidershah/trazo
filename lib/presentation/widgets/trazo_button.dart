import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// Visual variants available for [TrazoButton].
enum TrazoButtonVariant {
  /// Filled primary-green background, white text.
  primary,

  /// Outlined with primary-green border, transparent background, green text.
  secondary,

  /// Filled error-red background, white text.
  danger,

  /// Text-only (no background or border), green text.
  text,
}

/// A reusable button that follows the Trazo design system.
///
/// Supports four [TrazoButtonVariant]s, an optional leading [icon],
/// a [isLoading] state that swaps the label for a spinner, and automatic
/// disabled styling when [onPressed] is `null`.
///
/// ```dart
/// TrazoButton(
///   label: 'Get Started',
///   onPressed: () {},
///   variant: TrazoButtonVariant.primary,
/// )
/// ```
class TrazoButton extends StatelessWidget {
  /// Creates a Trazo-styled button.
  const TrazoButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.variant = TrazoButtonVariant.primary,
    this.isFullWidth = true,
    this.icon,
    this.isLoading = false,
  });

  /// The text label displayed inside the button.
  final String label;

  /// Called when the button is tapped. Pass `null` to disable the button.
  final VoidCallback? onPressed;

  /// The visual style of the button.
  final TrazoButtonVariant variant;

  /// Whether the button stretches to fill the available width.
  final bool isFullWidth;

  /// An optional icon displayed before the label.
  final IconData? icon;

  /// When `true`, replaces the label with a [CircularProgressIndicator].
  final bool isLoading;

  // ── Helpers ────────────────────────────────────────────────────────

  bool get _isDisabled => onPressed == null || isLoading;

  Color get _backgroundColor => switch (variant) {
    TrazoButtonVariant.primary => AppColors.primaryGreen,
    TrazoButtonVariant.secondary => Colors.transparent,
    TrazoButtonVariant.danger => AppColors.error,
    TrazoButtonVariant.text => Colors.transparent,
  };

  Color get _foregroundColor => switch (variant) {
    TrazoButtonVariant.primary => AppColors.textOnPrimary,
    TrazoButtonVariant.secondary => AppColors.primaryGreen,
    TrazoButtonVariant.danger => AppColors.textOnPrimary,
    TrazoButtonVariant.text => AppColors.primaryGreen,
  };

  BorderSide? get _borderSide => switch (variant) {
    TrazoButtonVariant.secondary => const BorderSide(
      color: AppColors.primaryGreen,
      width: 1.5,
    ),
    _ => BorderSide.none,
  };

  @override
  Widget build(BuildContext context) {
    final buttonStyle = ElevatedButton.styleFrom(
      backgroundColor: _backgroundColor,
      foregroundColor: _foregroundColor,
      disabledBackgroundColor: _backgroundColor.withAlpha(100),
      disabledForegroundColor: _foregroundColor.withAlpha(100),
      elevation: variant == TrazoButtonVariant.text ? 0 : 1,
      shadowColor: Colors.transparent,
      minimumSize: Size(
        isFullWidth ? double.infinity : 0,
        AppSpacing.buttonHeight,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusButton),
        side: _borderSide ?? BorderSide.none,
      ),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
    );

    final child =
        isLoading
            ? SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                valueColor: AlwaysStoppedAnimation<Color>(_foregroundColor),
              ),
            )
            : _buildLabel();

    return Opacity(
      opacity: _isDisabled ? 0.6 : 1.0,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: buttonStyle,
        child: child,
      ),
    );
  }

  Widget _buildLabel() {
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Text(label, style: AppTextStyles.buttonLabel.copyWith(color: _foregroundColor)),
        ],
      );
    }
    return Text(label, style: AppTextStyles.buttonLabel.copyWith(color: _foregroundColor));
  }
}
