import 'package:flutter/material.dart';

import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// A statistics card following the Trazo design system.
///
/// Rounded 16-radius, green-tint (`#F1F8E9`) background, padded 16.
/// Shows a small grey [label] and a large bold [value]. Optionally displays
/// a [trend] string with a directional arrow colored by [trendPositive].
///
/// ```dart
/// TrazoStatCard(
///   label: 'Total Spending',
///   value: 'Rs. 48,250',
///   trend: '+12%',
///   trendPositive: false,
/// )
/// ```
class TrazoStatCard extends StatelessWidget {
  /// Creates a stat card.
  const TrazoStatCard({
    required this.label,
    required this.value,
    super.key,
    this.trend,
    this.trendPositive,
  });

  /// Small descriptive label (e.g. `'Total Spending'`).
  final String label;

  /// Large bold value (e.g. `'Rs. 48,250'`).
  final String value;

  /// Optional trend text (e.g. `'+12%'`).
  final String? trend;

  /// Whether the trend is positive (`true` → green, `false` → red).
  /// Ignored when [trend] is `null`.
  final bool? trendPositive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: AppSpacing.paddingAllLg,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppSpacing.radiusStatCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: AppTextStyles.bodySmall),
          const SizedBox(height: AppSpacing.sm),
          Text(value, style: AppTextStyles.amountDisplay),
          if (trend != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _TrendBadge(
              trend: trend!,
              isPositive: trendPositive ?? true,
            ),
          ],
        ],
      ),
    );
  }
}

/// A small inline badge showing trend direction and percentage.
class _TrendBadge extends StatelessWidget {
  const _TrendBadge({required this.trend, required this.isPositive});

  final String trend;
  final bool isPositive;

  @override
  Widget build(BuildContext context) {
    final color = isPositive ? AppColors.incomeGreen : AppColors.expenseRed;
    final icon = isPositive ? Icons.trending_up : Icons.trending_down;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: AppSpacing.xs),
        Text(
          trend,
          style: AppTextStyles.bodySmall.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
