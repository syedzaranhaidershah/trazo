import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/trazo_button.dart';
import 'package:trazo/services/auth_providers.dart';

/// 01. Splash / Welcome screen matching the Trazo design mockup.
///
/// If an account is already signed in (persisted Firebase session),
/// cold start routes directly to the PIN / Biometric screen and never
/// shows the login screen again.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = ref.read(authServiceProvider).currentUser;
      if (user != null) {
        if (!user.emailVerified) {
          context.go(AppRoutes.verifyEmail, extra: user.email);
        } else {
          context.go(AppRoutes.pinLock);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          // Subtle bottom-left / bottom-right green wave tint from mockup
          Positioned(
            bottom: -60,
            left: -40,
            right: -40,
            child: Container(
              height: 240,
              decoration: BoxDecoration(
                color: AppColors.accentGreen.withAlpha(140),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.elliptical(320, 110),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.xxl,
              ),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  const TrazoLogoMark(size: 84),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'TRAZO',
                    style: AppTextStyles.headingLarge.copyWith(
                      fontSize: 32,
                      letterSpacing: 1.5,
                      color: AppColors.primaryGreenDark,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Your money, clearly traced',
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const Spacer(flex: 2),
                  Text(
                    'A privacy-first expense tracker\nthat reads payment screenshots\non-device.',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(),
                  TrazoButton(
                    label: 'Get Started',
                    onPressed: () => context.go(AppRoutes.onboarding),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable Trazo receipt + green checkmark brand emblem.
class TrazoLogoMark extends StatelessWidget {
  const TrazoLogoMark({super.key, this.size = 64});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size + 16,
      height: size + 8,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.receipt_long_rounded,
            size: size,
            color: AppColors.primaryGreenDark,
          ),
          Positioned(
            right: 0,
            bottom: 4,
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: const BoxDecoration(
                color: AppColors.primaryGreenLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check,
                size: size * 0.28,
                color: AppColors.textOnPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
