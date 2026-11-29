import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Manages the 256-bit encryption key for the SQLCipher database.
///
/// On first launch [getOrCreateKey] generates a cryptographically random
/// 32-byte key, hex-encodes it, and persists it in the platform secure
/// keystore (Android Keystore / iOS Secure Enclave via
/// [flutter_secure_storage]).  On subsequent launches the same key is
/// returned.
///
/// The key is **never** stored anywhere outside of the platform keystore.
/// It is passed directly to SQLCipher as a hex string using the
/// `PRAGMA key` / `PRAGMA hexkey` mechanism so the raw bytes are never
/// written to disk in plaintext.
class DatabaseKeyStore {
  DatabaseKeyStore({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
              iOptions: IOSOptions(
                accessibility: KeychainAccessibility.first_unlock_this_device,
              ),
            );

  static const _keyAlias = 'trazo_db_key_v1';

  /// Process-wide unlock gate. The encryption key may only be read from secure
  /// storage after a successful PIN or biometric unlock.
  static bool _isUnlocked = false;

  static bool get isUnlocked => _isUnlocked;

  /// Grants key-read access after a verified unlock.
  static void markUnlocked() {
    _isUnlocked = true;
  }

  /// Revokes key-read access immediately when the app locks.
  static void markLocked() {
    _isUnlocked = false;
  }

  final FlutterSecureStorage _storage;

  /// Returns the existing database key, or generates and stores a new one.
  ///
  /// Throws [StateError] if called while the app is locked.
  Future<String> getOrCreateKey() async {
    if (!_isUnlocked) {
      throw StateError(
        'Database key cannot be read while the app is locked.',
      );
    }
    final existing = await _storage.read(key: _keyAlias);
    if (existing != null && existing.length == 64) return existing;

    final key = _generateHexKey();
    await _storage.write(key: _keyAlias, value: key);
    return key;
  }

  /// Deletes the stored key — use only for testing or wipe-data flows.
  Future<void> deleteKey() => _storage.delete(key: _keyAlias);

  /// Generates a 32-byte CSPRNG key and returns it as a 64-char hex string.
  String _generateHexKey() {
    final rng = Random.secure();
    final bytes = Uint8List.fromList(
      List<int>.generate(32, (_) => rng.nextInt(256)),
    );
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
