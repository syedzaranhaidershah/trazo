import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/services/auth_providers.dart';
import 'package:trazo/services/auth_service.dart';

/// Email verification screen shown after Email/Password registration (or when
/// an unverified user attempts to sign in).
///
/// Polls `checkEmailVerified()` periodically and provides manual "Verify" and
/// "Resend" buttons. Once verified, signs out and redirects to the Login
/// screen so the user can log in with their verified email & password.
class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({super.key, this.email});

  final String? email;

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  Timer? _pollTimer;
  Timer? _cooldownTimer;
  int _resendCooldown = 0;
  bool _isChecking = false;
  bool _isResending = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    // Auto-check every 4 seconds so verification completes automatically
    // as soon as the user clicks the link in their email.
    _pollTimer = Timer.periodic(
      const Duration(seconds: 4),
      (_) => _checkVerification(silent: true),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _cooldownTimer?.cancel();
    super.dispose();
  }

  Future<void> _checkVerification({bool silent = false}) async {
    if (_isChecking) return;
    if (!silent) {
      setState(() {
        _isChecking = true;
        _statusMessage = null;
        _isError = false;
      });
    } else {
      _isChecking = true;
    }

    final authService = ref.read(authServiceProvider);
    final verified = await authService.checkEmailVerified();
    if (!mounted) return;

    if (verified) {
      _pollTimer?.cancel();
      // Sign out so the user logs in cleanly with their verified credentials.
      await authService.signOut();
      if (!mounted) return;
      context.go(
        AppRoutes.signIn,
        extra: 'Email verified! Please sign in with your email and password.',
      );
      return;
    }

    setState(() {
      _isChecking = false;
      if (!silent) {
        _isError = true;
        _statusMessage =
            'Email not verified yet. Open the verification link in your inbox (or spam folder), then try again.';
      }
    });
  }

  Future<void> _resendVerification() async {
    if (_isResending || _resendCooldown > 0) return;
    setState(() {
      _isResending = true;
      _statusMessage = null;
      _isError = false;
    });

    final result =
        await ref.read(authServiceProvider).sendEmailVerification();
    if (!mounted) return;

    switch (result) {
      case AuthNeedsVerification(:final message):
        _startCooldown();
        setState(() {
          _isResending = false;
          _isError = false;
          _statusMessage = message;
        });
      case AuthFailure(:final message):
        setState(() {
          _isResending = false;
          _isError = true;
          _statusMessage = message;
        });
      case AuthSuccess():
      case AuthCancelled():
        setState(() => _isResending = false);
    }
  }

  void _startCooldown() {
    _cooldownTimer?.cancel();
    setState(() => _resendCooldown = 30);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendCooldown <= 1) {
        timer.cancel();
        setState(() => _resendCooldown = 0);
      } else {
        setState(() => _resendCooldown--);
      }
    });
  }

  Future<void> _backToSignIn() async {
    _pollTimer?.cancel();
    await ref.read(authServiceProvider).signOut();
    if (!mounted) return;
    context.go(AppRoutes.signIn);
  }

  @override
  Widget build(BuildContext context) {
    final displayEmail = widget.email ??
        ref.read(authServiceProvider).currentUser?.email ??
        'your email';

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xxl,
              vertical: AppSpacing.xxl,
            ),
            child: Column(
              children: [
                const Spacer(flex: 2),
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: AppColors.accentGreen,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                  alignment: Alignment.center,
                  child: const Icon(
                    Icons.mark_email_unread_outlined,
                    size: 36,
                    color: AppColors.primaryGreenDark,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Verify Your Email',
                  style: AppTextStyles.headingLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'We sent a verification link to\n$displayEmail',
                  style: AppTextStyles.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Verify your email to continue, then sign in with your registered email and password.',
                  style: AppTextStyles.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),

                SizedBox(
                  width: double.infinity,
                  height: AppSpacing.buttonHeight,
                  child: ElevatedButton(
                    onPressed:
                        _isChecking ? null : () => _checkVerification(silent: false),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppSpacing.radiusPill,
                      ),
                    ),
                    child: _isChecking
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "I've Verified My Email",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                SizedBox(
                  width: double.infinity,
                  height: AppSpacing.buttonHeight,
                  child: OutlinedButton(
                    onPressed: (_isResending || _resendCooldown > 0)
                        ? null
                        : _resendVerification,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primaryGreenDark,
                      side: const BorderSide(color: AppColors.border, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppSpacing.radiusPill,
                      ),
                    ),
                    child: Text(
                      _resendCooldown > 0
                          ? 'Resend Email (${_resendCooldown}s)'
                          : 'Resend Verification Email',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                if (_statusMessage != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    decoration: BoxDecoration(
                      color: _isError
                          ? AppColors.error.withValues(alpha: 0.08)
                          : AppColors.accentGreen,
                      borderRadius: AppSpacing.radiusMd,
                      border: Border.all(
                        color: _isError
                            ? AppColors.error.withValues(alpha: 0.35)
                            : AppColors.primaryGreen.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _isError ? Icons.error_outline : Icons.info_outline,
                          size: 18,
                          color: _isError
                              ? AppColors.error
                              : AppColors.primaryGreenDark,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            _statusMessage!,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: AppSpacing.md),
                TextButton(
                  onPressed: _backToSignIn,
                  child: const Text('Back to Sign In'),
                ),
                const Spacer(flex: 3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
