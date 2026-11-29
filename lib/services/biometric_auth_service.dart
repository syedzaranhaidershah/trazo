import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Outcome of a biometric unlock attempt.
enum BiometricResult {
  success,
  unavailable,
  notEnrolled,
  cancelled,
  lockedOut,
  failed,
}

/// Wraps `local_auth` to provide biometric authentication with clean
/// fallback states when biometrics are unavailable, not enrolled, or fail.
class BiometricAuthService {
  BiometricAuthService({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  /// Returns `true` if device hardware supports biometrics and at least one
  /// biometric is enrolled.
  Future<bool> isAvailable() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!supported || !canCheck) return false;
      final available = await _localAuth.getAvailableBiometrics();
      return available.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  /// Prompts the user for biometric authentication.
  Future<BiometricResult> authenticate() async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!supported || !canCheck) {
        return BiometricResult.unavailable;
      }

      final available = await _localAuth.getAvailableBiometrics();
      if (available.isEmpty) {
        return BiometricResult.notEnrolled;
      }

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason: 'Unlock Trazo to access your encrypted finances',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      return didAuthenticate ? BiometricResult.success : BiometricResult.cancelled;
    } on PlatformException catch (e) {
      final code = e.code.toLowerCase();
      if (code.contains('notavailable') || code.contains('unavailable')) {
        return BiometricResult.unavailable;
      }
      if (code.contains('notenrolled')) {
        return BiometricResult.notEnrolled;
      }
      if (code.contains('lockedout') || code.contains('permanentlylockedout')) {
        return BiometricResult.lockedOut;
      }
      if (code.contains('cancel') || code.contains('userfallback')) {
        return BiometricResult.cancelled;
      }
      return BiometricResult.failed;
    } catch (_) {
      return BiometricResult.failed;
    }
  }
}
