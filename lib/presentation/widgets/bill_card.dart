import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// A card representing a recurring bill in the Trazo design system.
///
/// Similar in layout to [TrazoTransactionTile] but adds an optional
/// orange "Upcoming" chip when [isUpcoming] is `true`.
///
/// ```dart
/// TrazoBillCard(
///   title: 'Netflix',
///   payee: 'Streaming',
///   amount: 'Rs. 649',
///   dueDate: '01 Dec 2026',
///   iconData: Icons.tv,
///   isUpcoming: true,
///   onTap: () {},
/// )
/// ```
class TrazoBillCard extends StatelessWidget {
  /// Creates a bill card.
  const TrazoBillCard({
    required this.title,
    required this.payee,
    required this.amount,
    required this.dueDate,
    required this.iconData,
    super.key,
    this.isUpcoming = false,
    this.onTap,
  });

  /// Bill name (e.g. `'Netflix'`).
  final String title;

  /// Payee or category label.
  final String payee;

  /// Formatted amount string.
  final String amount;

  /// Due-date string (e.g. `'01 Dec 2026'`).
  final String dueDate;

  /// Icon for the bill category.
  final IconData iconData;

  /// Whether to show the orange "Upcoming" chip.
  final bool isUpcoming;

  /// Called when the card is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: AppColors.surface,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
      ),
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.xs,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        child: Padding(
          padding: AppSpacing.paddingAllLg,
          child: Row(
            children: [
              // ── Icon ───────────────────────────────────────────
              CircleAvatar(
                radius: AppSpacing.iconButtonSize / 2,
                backgroundColor: AppColors.accentGreen,
                child: Icon(iconData, color: AppColors.primaryGreen, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),

              // ── Title & payee ──────────────────────────────────
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      payee,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),

              // ── Amount, due date & badge ───────────────────────
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(dueDate, style: AppTextStyles.bodySmall),
                  if (isUpcoming) ...[
                    const SizedBox(height: AppSpacing.sm),
                    _UpcomingChip(),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Small orange "Upcoming" badge chip.
class _UpcomingChip extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.warning.withAlpha(30),
        borderRadius: BorderRadius.circular(AppSpacing.radiusChip),
      ),
      child: Text(
        'Upcoming',
        style: AppTextStyles.bodySmall.copyWith(
          color: AppColors.warning,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
