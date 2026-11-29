import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// 11. Insights screen with period toggle, donut breakdown, and spending trend.
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  bool _thisMonth = true;

  @override
  Widget build(BuildContext context) {
    final totalText = _thisMonth ? 'Rs. 48,250' : 'Rs. 139,400';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text('Insights', style: AppTextStyles.headingMedium),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period segmented toggle (frosted glass pill)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withValues(alpha: 0.72),
                          const Color(0xFFDDE3E0).withValues(alpha: 0.58),
                          Colors.white.withValues(alpha: 0.68),
                        ],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.85),
                        width: 1.2,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _SegmentButton(
                            label: 'This Month',
                            selected: _thisMonth,
                            onTap: () => setState(() => _thisMonth = true),
                          ),
                        ),
                        Expanded(
                          child: _SegmentButton(
                            label: 'Last 3 Months',
                            selected: !_thisMonth,
                            onTap: () => setState(() => _thisMonth = false),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Donut Chart + Category Breakdown
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppSpacing.radiusMd,
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 140,
                    height: 140,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            centerSpaceRadius: 42,
                            sectionsSpace: 2,
                            sections: [
                              PieChartSectionData(
                                value: 16890,
                                color: const Color(0xFFFFA726),
                                radius: 22,
                                showTitle: false,
                              ),
                              PieChartSectionData(
                                value: 12420,
                                color: const Color(0xFF29B6F6),
                                radius: 22,
                                showTitle: false,
                              ),
                              PieChartSectionData(
                                value: 9600,
                                color: AppColors.primaryGreen,
                                radius: 22,
                                showTitle: false,
                              ),
                              PieChartSectionData(
                                value: 6340,
                                color: const Color(0xFF7E57C2),
                                radius: 22,
                                showTitle: false,
                              ),
                              PieChartSectionData(
                                value: 3000,
                                color: const Color(0xFF66BB6A),
                                radius: 22,
                                showTitle: false,
                              ),
                            ],
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              totalText,
                              style: AppTextStyles.titleMedium.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text('Total', style: AppTextStyles.bodySmall),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.lg),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _InsightLegend(
                          color: Color(0xFFFFA726),
                          label: 'Food',
                          amount: 'Rs 16,890',
                        ),
                        SizedBox(height: 8),
                        _InsightLegend(
                          color: Color(0xFF29B6F6),
                          label: 'Transport',
                          amount: 'Rs 12,420',
                        ),
                        SizedBox(height: 8),
                        _InsightLegend(
                          color: AppColors.primaryGreen,
                          label: 'Utilities',
                          amount: 'Rs 9,600',
                        ),
                        SizedBox(height: 8),
                        _InsightLegend(
                          color: Color(0xFF7E57C2),
                          label: 'Shopping',
                          amount: 'Rs 6,340',
                        ),
                        SizedBox(height: 8),
                        _InsightLegend(
                          color: Color(0xFF66BB6A),
                          label: 'Education',
                          amount: 'Rs 3,000',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.xxl),
            Text('Spending Trend', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.md),

            // Line Chart
            Container(
              height: 190,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppSpacing.radiusMd,
              ),
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: AppColors.divider,
                      strokeWidth: 0.8,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          const labels = ['Nov 1', 'Nov 8', 'Nov 15', 'Nov 22'];
                          final idx = value.toInt();
                          if (idx < 0 || idx >= labels.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              labels[idx],
                              style: AppTextStyles.bodySmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      isCurved: true,
                      color: AppColors.primaryGreen,
                      barWidth: 3,
                      dotData: const FlDotData(show: true),
                      belowBarData: BarAreaData(
                        show: true,
                        color: AppColors.primaryGreenLight.withAlpha(35),
                      ),
                      spots: _thisMonth
                          ? const [
                              FlSpot(0, 12),
                              FlSpot(1, 18),
                              FlSpot(2, 26),
                              FlSpot(3, 48),
                            ]
                          : const [
                              FlSpot(0, 34),
                              FlSpot(1, 41),
                              FlSpot(2, 52),
                              FlSpot(3, 48),
                            ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          color: selected
              ? Colors.white.withValues(alpha: 0.92)
              : Colors.transparent,
          border: selected
              ? Border.all(
                  color: Colors.white,
                  width: 1,
                )
              : null,
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}

class _InsightLegend extends StatelessWidget {
  const _InsightLegend({
    required this.color,
    required this.label,
    required this.amount,
  });

  final Color color;
  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(amount, style: AppTextStyles.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}
