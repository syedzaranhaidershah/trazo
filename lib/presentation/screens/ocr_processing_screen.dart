import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/trazo_button.dart';

/// 08. OCR Processing screen showing receipt preview and extraction steps.
class OcrProcessingScreen extends StatefulWidget {
  const OcrProcessingScreen({super.key});

  @override
  State<OcrProcessingScreen> createState() => _OcrProcessingScreenState();
}

class _OcrProcessingScreenState extends State<OcrProcessingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Scanning Receipt...'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          children: [
            // Mock receipt preview card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.xxxl,
                horizontal: AppSpacing.xl,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFECEFE9),
                borderRadius: AppSpacing.radiusMd,
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.bolt,
                    size: 32,
                    color: AppColors.primaryGreenLight,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text('K-ELECTRIC', style: AppTextStyles.titleMedium),
                  const SizedBox(height: AppSpacing.md),
                  Text('Rs. 4,250', style: AppTextStyles.amountDisplay),
                  const SizedBox(height: AppSpacing.xs),
                  Text('23 Nov 2026', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text('Ref: KE-7846332', style: AppTextStyles.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ClipRRect(
              borderRadius: AppSpacing.radiusFull,
              child: const LinearProgressIndicator(
                value: 1.0,
                minHeight: 6,
                backgroundColor: AppColors.border,
                color: AppColors.primaryGreen,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            const _StepRow(label: 'Reading Receipt...'),
            const SizedBox(height: AppSpacing.md),
            const _StepRow(label: 'Finding Amount...'),
            const SizedBox(height: AppSpacing.md),
            const _StepRow(label: 'Detecting Merchant...'),
            const Spacer(),
            TrazoButton(
              label: 'Review Extracted Details',
              icon: Icons.check_circle_outline,
              onPressed: () => context.push(AppRoutes.review),
            ),
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.accentGreen,
                borderRadius: AppSpacing.radiusMd,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    size: 18,
                    color: AppColors.primaryGreenDark,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'On-Device OCR',
                    style: AppTextStyles.labelLarge.copyWith(
                      color: AppColors.primaryGreenDark,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 12,
          backgroundColor: AppColors.primaryGreenLight,
          child: Icon(Icons.check, size: 14, color: AppColors.textOnPrimary),
        ),
        const SizedBox(width: AppSpacing.md),
        Text(label, style: AppTextStyles.bodyLarge.copyWith(fontSize: 15)),
      ],
    );
  }
}
