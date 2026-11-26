import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/bill_card.dart';
import 'package:trazo/presentation/widgets/section_header.dart';

/// 05. Dashboard screen matching the Trazo design mockup.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          tooltip: 'Settings',
          onPressed: () => context.push(AppRoutes.settings),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Hello, User 👋',
              style: AppTextStyles.titleLarge,
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.document_scanner_outlined),
            tooltip: 'Import Payment Screenshot',
            onPressed: () => context.push(AppRoutes.importScreenshot),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            tooltip: 'Notifications',
            onPressed: () => context.go(AppRoutes.bills),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Monthly Spending Hero Card ───────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.sm,
              ),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.primaryGreenDark,
                      AppColors.primaryGreen,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: AppSpacing.radiusLg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Monthly Spending',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.textOnPrimary.withAlpha(220),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryGreenLight.withAlpha(80),
                            borderRadius: AppSpacing.radiusSm,
                          ),
                          child: const Text(
                            '↑ 12%',
                            style: TextStyle(
                              color: AppColors.textOnPrimary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Rs 48,250',
                          style: AppTextStyles.amountDisplay.copyWith(
                            color: AppColors.textOnPrimary,
                          ),
                        ),
                        // Mini bar preview matching mockup
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [14.0, 22.0, 18.0, 30.0, 24.0, 34.0]
                              .map(
                                (h) => Container(
                                  width: 6,
                                  height: h,
                                  margin: const EdgeInsets.only(left: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryGreenLight
                                        .withAlpha(200),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // ── Income & Expenses Row ───────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.xs,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _SummaryMiniCard(
                      label: 'Income',
                      value: 'Rs 75,000',
                      icon: Icons.arrow_downward,
                      iconColor: AppColors.incomeGreen,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _SummaryMiniCard(
                      label: 'Expenses',
                      value: 'Rs 48,250',
                      icon: Icons.arrow_upward,
                      iconColor: AppColors.expenseRed,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Category Overview ───────────────────────────────────────
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Text(
                'Category Overview',
                style: AppTextStyles.titleMedium,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppSpacing.radiusMd,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 112,
                      height: 112,
                      child: PieChart(
                        PieChartData(
                          centerSpaceRadius: 30,
                          sectionsSpace: 2,
                          sections: [
                            PieChartSectionData(
                              value: 35,
                              color: const Color(0xFFFFA726),
                              radius: 20,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: 25,
                              color: const Color(0xFF29B6F6),
                              radius: 20,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: 20,
                              color: AppColors.primaryGreen,
                              radius: 20,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: 20,
                              color: const Color(0xFF90A4AE),
                              radius: 20,
                              showTitle: false,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xl),
                    const Expanded(
                      child: Column(
                        children: [
                          _CategoryLegendRow(
                            color: Color(0xFFFFA726),
                            label: 'Food',
                            percent: '35%',
                          ),
                          SizedBox(height: 6),
                          _CategoryLegendRow(
                            color: Color(0xFF29B6F6),
                            label: 'Transport',
                            percent: '25%',
                          ),
                          SizedBox(height: 6),
                          _CategoryLegendRow(
                            color: AppColors.primaryGreen,
                            label: 'Utilities',
                            percent: '20%',
                          ),
                          SizedBox(height: 6),
                          _CategoryLegendRow(
                            color: Color(0xFF90A4AE),
                            label: 'Others',
                            percent: '20%',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Weekly Spending ─────────────────────────────────────────
            TrazoSectionHeader(
              title: 'Weekly Spending',
              actionLabel: 'View All',
              onAction: () => context.go(AppRoutes.insights),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: Container(
                height: 140,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppSpacing.radiusMd,
                ),
                child: BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    titlesData: const FlTitlesData(
                      topTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                    ),
                    barGroups: [
                      _bar(0, 6, false),
                      _bar(1, 9, true),
                      _bar(2, 5, false),
                      _bar(3, 12, true),
                      _bar(4, 7, false),
                      _bar(5, 14, true),
                      _bar(6, 10, false),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: AppSpacing.md),

            // ── Upcoming Bills ──────────────────────────────────────────
            TrazoSectionHeader(
              title: 'Upcoming Bills',
              actionLabel: 'View All',
              onAction: () => context.go(AppRoutes.bills),
            ),
            TrazoBillCard(
              title: 'Internet',
              payee: 'PTCL',
              amount: 'Rs 3,000',
              dueDate: 'Due: 25 Nov',
              iconData: Icons.wifi,
              isUpcoming: true,
              onTap: () => context.go(AppRoutes.bills),
            ),
          ],
        ),
      ),
    );
  }

  static BarChartGroupData _bar(int x, double y, bool highlighted) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          width: 14,
          color: highlighted
              ? AppColors.primaryGreenDark
              : AppColors.primaryGreenLight,
          borderRadius: BorderRadius.circular(4),
        ),
      ],
    );
  }
}

class _SummaryMiniCard extends StatelessWidget {
  const _SummaryMiniCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: AppSpacing.radiusMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 10,
                backgroundColor: iconColor.withAlpha(40),
                child: Icon(icon, size: 12, color: iconColor),
              ),
              const SizedBox(width: 6),
              Text(label, style: AppTextStyles.bodySmall),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(fontSize: 15),
          ),
        ],
      ),
    );
  }
}

class _CategoryLegendRow extends StatelessWidget {
  const _CategoryLegendRow({
    required this.color,
    required this.label,
    required this.percent,
  });

  final Color color;
  final String label;
  final String percent;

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
        Expanded(child: Text(label, style: AppTextStyles.bodySmall)),
        Text(
          percent,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
