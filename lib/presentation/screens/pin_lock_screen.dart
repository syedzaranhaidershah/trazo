import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/screens/splash_screen.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/pin_pad.dart';

/// 04. PIN / Biometric Unlock screen.
class PinLockScreen extends StatelessWidget {
  const PinLockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            children: [
              const Spacer(),
              const TrazoLogoMark(size: 52),
              const SizedBox(height: AppSpacing.lg),
              Text('Enter PIN', style: AppTextStyles.headingMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Enter any 6 digits to unlock',
                style: AppTextStyles.bodySmall,
              ),
              const SizedBox(height: AppSpacing.xxl),
              TrazoPinPad(
                pinLength: 6,
                onPinEntered: (_) => context.go(AppRoutes.dashboard),
              ),
              const SizedBox(height: AppSpacing.lg),
              TextButton.icon(
                onPressed: () => context.go(AppRoutes.dashboard),
                icon: const Icon(Icons.fingerprint),
                label: const Text('Unlock with Biometrics'),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
