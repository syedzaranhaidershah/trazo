import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';

/// 10. Saved Transaction / Transaction Details screen.
class TransactionDetailsScreen extends StatelessWidget {
  const TransactionDetailsScreen({required this.transactionId, super.key});

  final String transactionId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Transaction Details'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.lg),
            const CircleAvatar(
              radius: 34,
              backgroundColor: AppColors.primaryGreenLight,
              child: Icon(Icons.bolt, size: 34, color: AppColors.textOnPrimary),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Rs. 4,250', style: AppTextStyles.amountDisplay),
            const SizedBox(height: AppSpacing.xs),
            Text('K-Electric', style: AppTextStyles.titleMedium),
            const SizedBox(height: AppSpacing.xxxl),

            const _DetailRow(
              icon: Icons.calendar_today_outlined,
              label: '23 Nov 2026',
            ),
            const Divider(height: AppSpacing.xl),
            _DetailRow(
              icon: Icons.person_outline,
              label:
                  'Ref: ${transactionId.isEmpty ? "KE-7846332" : transactionId}',
            ),
            const Divider(height: AppSpacing.xl),
            const _DetailRow(
              icon: Icons.category_outlined,
              label: 'Category: Utilities',
            ),
            const Divider(height: AppSpacing.xl),
            const _DetailRow(
              icon: Icons.phone_android_outlined,
              label: 'Source: Imported Screenshot',
            ),

            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: AppSpacing.buttonHeight,
                    child: OutlinedButton.icon(
                      onPressed: () => context.push(AppRoutes.review),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: AppColors.scaffoldBackground,
                        foregroundColor: AppColors.textPrimary,
                        side: BorderSide.none,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.radiusPill,
                        ),
                      ),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: SizedBox(
                    height: AppSpacing.buttonHeight,
                    child: FilledButton.icon(
                      onPressed: () => context.go(AppRoutes.transactions),
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFFFEBEE),
                        foregroundColor: AppColors.error,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppSpacing.radiusPill,
                        ),
                      ),
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Delete'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.md),
        Text(label, style: AppTextStyles.bodyLarge.copyWith(fontSize: 15)),
      ],
    );
  }
}
