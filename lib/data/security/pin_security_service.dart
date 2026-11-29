import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Outcome of a PIN verification attempt.
sealed class PinVerifyResult {
  const PinVerifyResult();
}

class PinVerifySuccess extends PinVerifyResult {
  const PinVerifySuccess();
}

class PinVerifyWrong extends PinVerifyResult {
  const PinVerifyWrong({required this.attemptsRemaining});
  final int attemptsRemaining;
}

class PinVerifyLockedOut extends PinVerifyResult {
  const PinVerifyLockedOut({required this.remaining});
  final Duration remaining;
}

class PinVerifyNotSet extends PinVerifyResult {
  const PinVerifyNotSet();
}

/// Manages salted, iterated SHA-256 PIN storage and 5-attempt 30s lockout.
///
/// Stored keys in [FlutterSecureStorage]:
/// - `trazo_pin_salt_v1`: 16-byte random salt (hex)
/// - `trazo_pin_hash_v1`: 10,000-round salted SHA-256 digest (hex)
/// - `trazo_pin_failed_attempts_v1`: consecutive wrong attempts
/// - `trazo_pin_lockout_until_v1`: UTC epoch milliseconds when lockout expires
class PinSecurityService {
  PinSecurityService({
    FlutterSecureStorage? storage,
    DateTime Function()? now,
  })  : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            ),
        _now = now ?? DateTime.now;

  static const int maxAttempts = 5;
  static const Duration lockoutDuration = Duration(seconds: 30);
  static const int _hashRounds = 10000;

  static const _saltKey = 'trazo_pin_salt_v1';
  static const _hashKey = 'trazo_pin_hash_v1';
  static const _attemptsKey = 'trazo_pin_failed_attempts_v1';
  static const _lockoutUntilKey = 'trazo_pin_lockout_until_v1';
  static const _ownerUidKey = 'trazo_owner_uid_v1';

  final FlutterSecureStorage _storage;
  final DateTime Function() _now;

  Future<String?> _safeRead(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (_) {
      return null;
    }
  }

  /// Returns the recorded owner Firebase UID, or `null` if none yet.
  Future<String?> getOwnerUid() => _safeRead(_ownerUidKey);

  /// Records the owner Firebase UID for this device's encrypted database.
  Future<void> setOwnerUid(String uid) =>
      _storage.write(key: _ownerUidKey, value: uid);

  /// Clears only the stored PIN (e.g. for Forgot-PIN recovery).
  /// The database encryption key is independent and is NOT deleted.
  Future<void> clearPin() async {
    await _storage.delete(key: _saltKey);
    await _storage.delete(key: _hashKey);
    await _clearLockoutState();
  }

  /// Clears owner UID and PIN when switching to a different account after erase.
  Future<void> clearOwnerAndPin() async {
    await clearPin();
    await _storage.delete(key: _ownerUidKey);
  }

  /// Returns `true` if a PIN has already been configured.
  Future<bool> hasPin() async {
    final hash = await _safeRead(_hashKey);
    final salt = await _safeRead(_saltKey);
    return hash != null && hash.isNotEmpty && salt != null && salt.isNotEmpty;
  }

  /// Stores a newly created [pin] hashed with a fresh random 16-byte salt.
  Future<void> setPin(String pin) async {
    if (!RegExp(r'^\d{4,8}$').hasMatch(pin)) {
      throw ArgumentError('PIN must be 4 to 8 digits.');
    }
    final saltBytes = _generateSalt(16);
    final saltHex = _toHex(saltBytes);
    final hashHex = _hashPin(pin, saltBytes);

    await _storage.write(key: _saltKey, value: saltHex);
    await _storage.write(key: _hashKey, value: hashHex);
    await _clearLockoutState();
  }

  /// Returns the remaining lockout duration if currently locked out, or `null`.
  Future<Duration?> getRemainingLockout() async {
    final raw = await _safeRead(_lockoutUntilKey);
    if (raw == null) return null;
    final untilMs = int.tryParse(raw);
    if (untilMs == null) return null;

    final nowMs = _now().toUtc().millisecondsSinceEpoch;
    final diffMs = untilMs - nowMs;
    if (diffMs <= 0) {
      await _clearLockoutState();
      return null;
    }
    return Duration(milliseconds: diffMs);
  }

  /// Verifies [pin] against the stored salted hash, enforcing a 30s lockout
  /// after [maxAttempts] (5) wrong PINs.
  Future<PinVerifyResult> verifyPin(String pin) async {
    final lockout = await getRemainingLockout();
    if (lockout != null) {
      return PinVerifyLockedOut(remaining: lockout);
    }

    final saltHex = await _storage.read(key: _saltKey);
    final storedHash = await _storage.read(key: _hashKey);
    if (saltHex == null || storedHash == null) {
      return const PinVerifyNotSet();
    }

    final saltBytes = _fromHex(saltHex);
    final candidateHash = _hashPin(pin, saltBytes);

    if (_constantTimeEquals(candidateHash, storedHash)) {
      await _clearLockoutState();
      return const PinVerifySuccess();
    }

    final prevAttempts =
        int.tryParse(await _storage.read(key: _attemptsKey) ?? '') ?? 0;
    final nextAttempts = prevAttempts + 1;

    if (nextAttempts >= maxAttempts) {
      final until = _now().toUtc().add(lockoutDuration).millisecondsSinceEpoch;
      await _storage.write(key: _lockoutUntilKey, value: until.toString());
      await _storage.write(key: _attemptsKey, value: '0');
      return const PinVerifyLockedOut(remaining: lockoutDuration);
    }

    await _storage.write(key: _attemptsKey, value: nextAttempts.toString());
    return PinVerifyWrong(attemptsRemaining: maxAttempts - nextAttempts);
  }

  Future<void> _clearLockoutState() async {
    await _storage.delete(key: _attemptsKey);
    await _storage.delete(key: _lockoutUntilKey);
  }

  Uint8List _generateSalt(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rng.nextInt(256)),
    );
  }

  String _hashPin(String pin, Uint8List salt) {
    final pinBytes = utf8.encode(pin);
    List<int> digest = sha256.convert([...salt, ...pinBytes]).bytes;
    for (var i = 1; i < _hashRounds; i++) {
      digest = sha256.convert([...digest, ...salt, ...pinBytes]).bytes;
    }
    return _toHex(digest);
  }

  String _toHex(List<int> bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  Uint8List _fromHex(String hex) {
    final out = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < out.length; i++) {
      out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return out;
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
