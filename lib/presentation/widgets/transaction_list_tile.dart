import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// A single transaction row following the Trazo design system.
///
/// Layout: `[CircleAvatar(icon)] [title / subtitle] [amount / date]`
///
/// Rendered inside a white card with 12-radius corners and slight elevation.
///
/// ```dart
/// TrazoTransactionTile(
///   title: 'Grocery Store',
///   subtitle: 'Food & Dining',
///   amount: '- Rs. 1,250',
///   date: '24 Nov 2026',
///   categoryIcon: Icons.shopping_cart,
///   onTap: () {},
/// )
/// ```
class TrazoTransactionTile extends StatelessWidget {
  /// Creates a transaction list tile.
  const TrazoTransactionTile({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.date,
    required this.categoryIcon,
    super.key,
    this.categoryColor,
    this.onTap,
  });

  /// Primary label – merchant or description.
  final String title;

  /// Secondary label – category name.
  final String subtitle;

  /// Formatted amount string (e.g. `'- Rs. 1,250'`).
  final String amount;

  /// Formatted date string (e.g. `'24 Nov 2026'`).
  final String date;

  /// Icon representing the transaction category.
  final IconData categoryIcon;

  /// Optional tint for the category circle. Defaults to [AppColors.accentGreen].
  final Color? categoryColor;

  /// Called when the tile is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final circleBg = categoryColor ?? AppColors.accentGreen;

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
              // ── Category icon ──────────────────────────────────
              CircleAvatar(
                radius: AppSpacing.iconButtonSize / 2,
                backgroundColor: circleBg,
                child: Icon(
                  categoryIcon,
                  color: AppColors.primaryGreen,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppSpacing.md),

              // ── Title & subtitle ───────────────────────────────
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
                      subtitle,
                      style: AppTextStyles.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),

              // ── Amount & date ──────────────────────────────────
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
                  Text(date, style: AppTextStyles.bodySmall),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
