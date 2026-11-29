import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/data/repositories/settings_repository.dart';
import 'package:trazo/data/security/database_key_store.dart';
import 'package:trazo/data/security/pin_security_service.dart';
import 'package:trazo/services/biometric_auth_service.dart';

final pinSecurityServiceProvider = Provider<PinSecurityService>((ref) {
  return PinSecurityService();
});

final biometricAuthServiceProvider = Provider<BiometricAuthService>((ref) {
  return BiometricAuthService();
});

@immutable
class AppLockState {
  const AppLockState({
    this.isUnlocked = false,
    this.autoLockMinutes = 1,
    this.biometricEnabled = true,
    this.isBiometricPromptActive = false,
  });

  final bool isUnlocked;
  final int autoLockMinutes;
  final bool biometricEnabled;
  final bool isBiometricPromptActive;

  AppLockState copyWith({
    bool? isUnlocked,
    int? autoLockMinutes,
    bool? biometricEnabled,
    bool? isBiometricPromptActive,
  }) {
    return AppLockState(
      isUnlocked: isUnlocked ?? this.isUnlocked,
      autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      isBiometricPromptActive:
          isBiometricPromptActive ?? this.isBiometricPromptActive,
    );
  }
}

class AppLockController extends StateNotifier<AppLockState> {
  AppLockController({
    Future<void> Function()? closeDatabase,
    Future<({int autoLockMinutes, bool biometricEnabled})> Function()?
        loadPolicy,
  })  : _closeDatabase = closeDatabase ?? DatabaseService.instance.close,
        _loadPolicy = loadPolicy ?? _defaultLoadPolicy,
        super(const AppLockState());

  static Future<({int autoLockMinutes, bool biometricEnabled})>
      _defaultLoadPolicy() async {
    final settings = await SettingsRepository(DatabaseService.instance).get();
    return (
      autoLockMinutes: settings.autoLockMinutes,
      biometricEnabled: settings.biometricEnabled,
    );
  }

  final Future<void> Function() _closeDatabase;
  final Future<({int autoLockMinutes, bool biometricEnabled})> Function()
      _loadPolicy;
  Timer? _inactivityTimer;
  VoidCallback? onAutoLocked;

  /// Marks the app unlocked, releases the DB key gate, loads settings, and
  /// starts the inactivity timer.
  Future<void> unlock() async {
    DatabaseKeyStore.markUnlocked();
    var autoLockMinutes = state.autoLockMinutes;
    var biometricEnabled = state.biometricEnabled;

    try {
      final policy = await _loadPolicy();
      autoLockMinutes = policy.autoLockMinutes;
      biometricEnabled = policy.biometricEnabled;
    } catch (_) {
      // Keep defaults if SQLCipher channel isn't available (e.g. widget tests).
    }

    state = state.copyWith(
      isUnlocked: true,
      autoLockMinutes: autoLockMinutes,
      biometricEnabled: biometricEnabled,
      isBiometricPromptActive: false,
    );
    _resetInactivityTimer();
  }

  /// Locks the app, revokes DB key access, and closes SQLCipher.
  Future<void> lock() async {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
    DatabaseKeyStore.markLocked();
    state = state.copyWith(isUnlocked: false);
    try {
      await _closeDatabase();
    } catch (_) {
      // Ignore close errors if DB was never opened.
    }
  }

  void setBiometricPromptActive(bool active) {
    state = state.copyWith(isBiometricPromptActive: active);
  }

  void updatePolicy({int? autoLockMinutes, bool? biometricEnabled}) {
    state = state.copyWith(
      autoLockMinutes: autoLockMinutes ?? state.autoLockMinutes,
      biometricEnabled: biometricEnabled ?? state.biometricEnabled,
    );
    if (state.isUnlocked) {
      _resetInactivityTimer();
    }
  }

  /// Resets the inactivity countdown on user pointer interaction.
  void recordUserActivity() {
    if (!state.isUnlocked) return;
    _resetInactivityTimer();
  }

  void _resetInactivityTimer() {
    _inactivityTimer?.cancel();
    final minutes = state.autoLockMinutes;
    if (minutes <= 0) return;

    _inactivityTimer = Timer(Duration(minutes: minutes), () async {
      await lock();
      onAutoLocked?.call();
    });
  }

  @override
  void dispose() {
    _inactivityTimer?.cancel();
    super.dispose();
  }
}

final appLockProvider =
    StateNotifierProvider<AppLockController, AppLockState>((ref) {
  return AppLockController();
});
