import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/trazo_button.dart';

/// 02. Onboarding screen highlighting Trazo's core privacy-first workflow.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _currentPage = 0;

  static const _steps = [
    (
      number: '1',
      title: 'Import Receipts',
      subtitle: 'Share payment screenshots',
    ),
    (
      number: '2',
      title: 'Review Transactions',
      subtitle: 'Confirm the details',
    ),
    (
      number: '3',
      title: 'Data Stays On Device',
      subtitle: 'Your privacy, our priority',
    ),
  ];

  void _onNext() {
    if (_currentPage < 2) {
      setState(() => _currentPage++);
    } else {
      context.go(AppRoutes.signIn);
    }
  }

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
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => context.go(AppRoutes.signIn),
                  child: const Text('Skip'),
                ),
              ),
              const Spacer(),
              // Phone + receipt illustration
              Container(
                width: 168,
                height: 168,
                decoration: BoxDecoration(
                  color: AppColors.accentGreen.withAlpha(160),
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 84,
                      height: 128,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.primaryGreenDark,
                          width: 3,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_outlined,
                            size: 36,
                            color: AppColors.primaryGreenDark,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            width: 44,
                            height: 4,
                            color: AppColors.border,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            width: 32,
                            height: 4,
                            color: AppColors.border,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      right: 22,
                      bottom: 24,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryGreenLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.check,
                          size: 20,
                          color: AppColors.textOnPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              Text(
                'Track Your\nExpenses Easily',
                style: AppTextStyles.headingLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              ...List.generate(_steps.length, (index) {
                final step = _steps[index];
                final isHighlighted = index == _currentPage;
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: isHighlighted
                            ? AppColors.primaryGreen
                            : AppColors.primaryGreenLight,
                        child: Text(
                          step.number,
                          style: const TextStyle(
                            color: AppColors.textOnPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              step.title,
                              style: AppTextStyles.titleMedium.copyWith(
                                fontSize: 15,
                              ),
                            ),
                            Text(
                              step.subtitle,
                              style: AppTextStyles.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const Spacer(),
              TrazoButton(
                label: _currentPage < 2 ? 'Next' : 'Continue',
                onPressed: _onNext,
              ),
              const SizedBox(height: AppSpacing.lg),
              // Page indicator dots
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(3, (index) {
                  final active = index == _currentPage;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 18 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primaryGreen : AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
