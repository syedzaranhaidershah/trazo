import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/data/security/pin_security_service.dart';
import 'package:trazo/presentation/screens/splash_screen.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/presentation/widgets/pin_pad.dart';
import 'package:trazo/services/app_lock_provider.dart';
import 'package:trazo/services/biometric_auth_service.dart';

enum _PinScreenMode { loading, createPin, confirmPin, enterPin }

/// 04. PIN / Biometric Unlock (and first-run PIN setup) screen.
class PinLockScreen extends ConsumerStatefulWidget {
  const PinLockScreen({super.key});

  @override
  ConsumerState<PinLockScreen> createState() => _PinLockScreenState();
}

class _PinLockScreenState extends ConsumerState<PinLockScreen> {
  _PinScreenMode _mode = _PinScreenMode.loading;
  String? _pendingPin;
  String? _statusMessage;
  bool _isError = false;
  int _padResetCounter = 0;
  int _lockoutSeconds = 0;
  Timer? _lockoutTimer;
  bool _biometricAvailable = false;

  @override
  void initState() {
    super.initState();
    _initLockScreen();
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    super.dispose();
  }

  Future<void> _initLockScreen() async {
    final pinService = ref.read(pinSecurityServiceProvider);
    final bioService = ref.read(biometricAuthServiceProvider);

    var hasPin = false;
    Duration? remainingLockout;
    var bioAvailable = false;

    try {
      hasPin = await pinService.hasPin().timeout(
            const Duration(seconds: 3),
            onTimeout: () => false,
          );
      if (hasPin) {
        remainingLockout = await pinService.getRemainingLockout().timeout(
              const Duration(seconds: 3),
              onTimeout: () => null,
            );
      }
      bioAvailable = await bioService.isAvailable().timeout(
            const Duration(seconds: 3),
            onTimeout: () => false,
          );
    } catch (_) {
      // Fall back to PIN setup/entry if secure storage or biometrics threw.
    }

    if (!mounted) return;

    if (!hasPin) {
      setState(() {
        _mode = _PinScreenMode.createPin;
        _biometricAvailable = bioAvailable;
        _statusMessage = 'Create a 6-digit PIN to protect your encrypted data.';
        _isError = false;
      });
      return;
    }

    setState(() {
      _mode = _PinScreenMode.enterPin;
      _biometricAvailable = bioAvailable;
    });

    if (remainingLockout != null) {
      _startLockoutCountdown(remainingLockout);
      return;
    }

    final lockState = ref.read(appLockProvider);
    if (lockState.biometricEnabled && bioAvailable) {
      await _tryBiometricUnlock(silentFallback: true);
    }
  }

  void _startLockoutCountdown(Duration remaining) {
    _lockoutTimer?.cancel();
    final initialSeconds = remaining.inSeconds.clamp(1, 30);
    setState(() {
      _lockoutSeconds = initialSeconds;
      _isError = true;
      _statusMessage =
          'Too many wrong PIN attempts. Try again in $_lockoutSeconds s.';
      _padResetCounter++;
    });

    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_lockoutSeconds <= 1) {
        timer.cancel();
        setState(() {
          _lockoutSeconds = 0;
          _isError = false;
          _statusMessage = 'You can try entering your PIN again.';
        });
      } else {
        setState(() {
          _lockoutSeconds--;
          _statusMessage =
              'Too many wrong PIN attempts. Try again in $_lockoutSeconds s.';
        });
      }
    });
  }

  Future<void> _completeUnlock() async {
    await ref.read(appLockProvider.notifier).unlock();
    if (!mounted) return;
    context.go(AppRoutes.dashboard);
  }

  Future<void> _onPinEntered(String pin) async {
    if (_lockoutSeconds > 0) return;

    final pinService = ref.read(pinSecurityServiceProvider);

    switch (_mode) {
      case _PinScreenMode.loading:
        return;

      case _PinScreenMode.createPin:
        setState(() {
          _pendingPin = pin;
          _mode = _PinScreenMode.confirmPin;
          _padResetCounter++;
          _statusMessage = 'Re-enter your 6-digit PIN to confirm.';
          _isError = false;
        });
        return;

      case _PinScreenMode.confirmPin:
        if (pin != _pendingPin) {
          setState(() {
            _pendingPin = null;
            _mode = _PinScreenMode.createPin;
            _padResetCounter++;
            _statusMessage = 'PINs did not match. Please create a 6-digit PIN.';
            _isError = true;
          });
          return;
        }
        await pinService.setPin(pin);
        await _completeUnlock();
        return;

      case _PinScreenMode.enterPin:
        final result = await pinService.verifyPin(pin);
        if (!mounted) return;
        switch (result) {
          case PinVerifySuccess():
            await _completeUnlock();
          case PinVerifyWrong(:final attemptsRemaining):
            setState(() {
              _padResetCounter++;
              _isError = true;
              _statusMessage =
                  'Incorrect PIN. $attemptsRemaining attempt(s) remaining.';
            });
          case PinVerifyLockedOut(:final remaining):
            _startLockoutCountdown(remaining);
          case PinVerifyNotSet():
            setState(() {
              _mode = _PinScreenMode.createPin;
              _padResetCounter++;
              _statusMessage = 'Please set up a 6-digit PIN.';
              _isError = false;
            });
        }
    }
  }

  Future<void> _tryBiometricUnlock({bool silentFallback = false}) async {
    if (_lockoutSeconds > 0) return;

    final lockCtrl = ref.read(appLockProvider.notifier);
    final bioService = ref.read(biometricAuthServiceProvider);

    lockCtrl.setBiometricPromptActive(true);
    final result = await bioService.authenticate();
    lockCtrl.setBiometricPromptActive(false);
    if (!mounted) return;

    switch (result) {
      case BiometricResult.success:
        await _completeUnlock();
      case BiometricResult.unavailable:
        if (!silentFallback) {
          setState(() {
            _isError = false;
            _statusMessage =
                'Biometrics unavailable on this device. Enter your PIN.';
          });
        }
      case BiometricResult.notEnrolled:
        if (!silentFallback) {
          setState(() {
            _isError = false;
            _statusMessage =
                'No biometrics enrolled on this device. Enter your PIN.';
          });
        }
      case BiometricResult.lockedOut:
        setState(() {
          _isError = true;
          _statusMessage =
              'Biometrics temporarily locked. Please enter your PIN.';
        });
      case BiometricResult.failed:
        setState(() {
          _isError = true;
          _statusMessage =
              'Biometric authentication failed. Please enter your PIN.';
        });
      case BiometricResult.cancelled:
        if (!silentFallback) {
          setState(() {
            _isError = false;
            _statusMessage = 'Enter your PIN to unlock.';
          });
        }
    }
  }

  Future<void> _handleForgotPin() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Forgot PIN?'),
        content: const Text(
          'Re-authenticate with your account to reset your PIN. Your encrypted data will stay safe on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Re-authenticate'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await ref.read(pinSecurityServiceProvider).clearPin();
    if (!mounted) return;
    context.go(AppRoutes.signIn);
  }

  String get _title {
    switch (_mode) {
      case _PinScreenMode.loading:
        return 'Preparing Lock...';
      case _PinScreenMode.createPin:
        return 'Create PIN';
      case _PinScreenMode.confirmPin:
        return 'Confirm PIN';
      case _PinScreenMode.enterPin:
        return 'Enter PIN';
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLockedOut = _lockoutSeconds > 0;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SizedBox(
          width: double.infinity,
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
              Text(_title, style: AppTextStyles.headingMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                _statusMessage ?? 'Enter your 6-digit PIN to unlock',
                style: AppTextStyles.bodySmall.copyWith(
                  color: _isError ? AppColors.error : AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              if (_mode == _PinScreenMode.loading)
                const CircularProgressIndicator(color: AppColors.primaryGreen)
              else
                TrazoPinPad(
                  key: ValueKey(_padResetCounter),
                  pinLength: 6,
                  enabled: !isLockedOut,
                  onPinEntered: _onPinEntered,
                ),
              const SizedBox(height: AppSpacing.lg),
              if (_mode == _PinScreenMode.enterPin && !isLockedOut) ...[
                TextButton.icon(
                  onPressed: () => _tryBiometricUnlock(silentFallback: false),
                  icon: const Icon(Icons.fingerprint),
                  label: Text(
                    _biometricAvailable
                        ? 'Unlock with Biometrics'
                        : 'Use Biometrics (Fallback to PIN)',
                  ),
                ),
                TextButton(
                  onPressed: _handleForgotPin,
                  child: const Text('Forgot PIN?'),
                ),
              ],
              const Spacer(),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
