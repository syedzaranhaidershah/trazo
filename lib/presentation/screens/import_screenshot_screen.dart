import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/trazo_button.dart';

/// 07. Import Screenshot screen with gallery picker and supported apps.
class ImportScreenshotScreen extends StatelessWidget {
  const ImportScreenshotScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        title: const Text('Import Receipt'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            children: [
              const Spacer(),
              // Phone + share badge illustration
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withAlpha(150),
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 68,
                      height: 104,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppColors.primaryGreenDark,
                          width: 2.5,
                        ),
                      ),
                      child: const Icon(
                        Icons.receipt_long_outlined,
                        size: 32,
                        color: AppColors.primaryGreenDark,
                      ),
                    ),
                    Positioned(
                      right: 20,
                      top: 32,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.share,
                          size: 16,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Share a Payment\nScreenshot',
                style: AppTextStyles.headingMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Use the share menu from your bank or wallet app and select "Trazo".',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              TrazoButton(
                label: 'Pick from Gallery',
                onPressed: () => context.push(AppRoutes.ocrProcessing),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Supported Apps',
                style: AppTextStyles.bodySmall.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _AppBadge(label: 'SadaPay', color: Colors.teal),
                  const SizedBox(width: AppSpacing.md),
                  _AppBadge(label: 'JazzCash', color: Colors.amber.shade800),
                  const SizedBox(width: AppSpacing.md),
                  _AppBadge(label: 'Easypaisa', color: Colors.green.shade700),
                  const SizedBox(width: AppSpacing.md),
                  const _AppBadge(label: 'More', color: Colors.grey),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentGreen,
                  borderRadius: AppSpacing.radiusPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 16,
                      color: AppColors.primaryGreenDark,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      'Processed on your device',
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.primaryGreenDark,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppBadge extends StatelessWidget {
  const _AppBadge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: AppSpacing.radiusSm,
        border: Border.all(color: color.withAlpha(80)),
      ),
      alignment: Alignment.center,
      child: Text(
        label.substring(0, 2).toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
