import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// Confidence levels for the [TrazoConfidenceBanner].
enum ConfidenceLevel {
  /// Low confidence – amber/yellow background, warning icon.
  low,

  /// Medium confidence – orange-tinted background, info icon.
  medium,

  /// High confidence – green background, check icon.
  high,
}

/// A banner strip indicating OCR confidence level in the Trazo design system.
///
/// Used on the Review & Edit screen to warn users about low-confidence
/// fields extracted from receipt screenshots.
///
/// ```dart
/// TrazoConfidenceBanner(
///   message: 'Some fields may need manual correction.',
///   level: ConfidenceLevel.low,
/// )
/// ```
class TrazoConfidenceBanner extends StatelessWidget {
  /// Creates a confidence banner.
  const TrazoConfidenceBanner({
    required this.message,
    required this.level,
    super.key,
  });

  /// The human-readable message to display.
  final String message;

  /// The confidence level which determines colours and icon.
  final ConfidenceLevel level;

  // ── Helpers ────────────────────────────────────────────────────────

  Color get _backgroundColor => switch (level) {
    ConfidenceLevel.low => const Color(0xFFFFF8E1), // amber-50
    ConfidenceLevel.medium => const Color(0xFFFFF3E0), // orange-50
    ConfidenceLevel.high => AppColors.accentGreen,
  };

  Color get _iconColor => switch (level) {
    ConfidenceLevel.low => const Color(0xFFF9A825), // amber-800
    ConfidenceLevel.medium => AppColors.warning,
    ConfidenceLevel.high => AppColors.primaryGreen,
  };

  IconData get _iconData => switch (level) {
    ConfidenceLevel.low => Icons.warning_amber_rounded,
    ConfidenceLevel.medium => Icons.info_outline,
    ConfidenceLevel.high => Icons.check_circle_outline,
  };

  Color get _textColor => switch (level) {
    ConfidenceLevel.low => const Color(0xFFF57F17), // amber-900
    ConfidenceLevel.medium => const Color(0xFFE65100), // orange-900
    ConfidenceLevel.high => AppColors.primaryGreenDark,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: _backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      child: Row(
        children: [
          Icon(_iconData, color: _iconColor, size: 20),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.bodySmall.copyWith(
                color: _textColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
