import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// A section header row following the Trazo design system.
///
/// Displays a [title] on the left (16sp semi-bold) and an optional
/// [actionLabel] link on the right (14sp green), typically "View All >".
///
/// ```dart
/// TrazoSectionHeader(
///   title: 'Recent Transactions',
///   actionLabel: 'View All',
///   onAction: () => _navigateToAll(),
/// )
/// ```
class TrazoSectionHeader extends StatelessWidget {
  /// Creates a section header.
  const TrazoSectionHeader({
    required this.title,
    super.key,
    this.actionLabel,
    this.onAction,
  });

  /// Left-aligned section title.
  final String title;

  /// Optional right-aligned action text (e.g. `'View All'`).
  final String? actionLabel;

  /// Called when the action label is tapped.
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.titleMedium),
          if (actionLabel != null)
            GestureDetector(
              onTap: onAction,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionLabel!, style: AppTextStyles.labelLarge),
                  const SizedBox(width: AppSpacing.xs),
                  const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: Color(0xFF2E7D32), // AppColors.primaryGreen
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
