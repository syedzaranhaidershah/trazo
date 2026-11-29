import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/data/security/database_key_store.dart';
import 'package:trazo/data/security/pin_security_service.dart';
import 'package:trazo/presentation/screens/pin_lock_screen.dart';
import 'package:trazo/services/app_lock_provider.dart';
import 'package:trazo/services/biometric_auth_service.dart';

class _InMemorySecureStorage implements FlutterSecureStorage {
  final Map<String, String> data = {};

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      data[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      data.remove(key);
    } else {
      data[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    data.remove(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeLocalAuth implements LocalAuthentication {
  _FakeLocalAuth({
    this.supported = true,
    this.enrolled = const [BiometricType.fingerprint],
    this.authResult = true,
    this.errorToThrow,
  });

  final bool supported;
  final List<BiometricType> enrolled;
  final bool authResult;
  final Object? errorToThrow;

  @override
  Future<bool> isDeviceSupported() async => supported;

  @override
  Future<bool> get canCheckBiometrics async => supported;

  @override
  Future<List<BiometricType>> getAvailableBiometrics() async => enrolled;

  @override
  Future<bool> authenticate({
    required String localizedReason,
    Iterable<Object> authMessages = const [],
    AuthenticationOptions options = const AuthenticationOptions(),
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return authResult;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  tearDown(() {
    DatabaseKeyStore.markLocked();
  });

  group('PinSecurityService', () {
    test('stores PIN hashed with random salt and verifies correctly', () async {
      final storage = _InMemorySecureStorage();
      final service = PinSecurityService(storage: storage);

      expect(await service.hasPin(), isFalse);
      await service.setPin('123456');
      expect(await service.hasPin(), isTrue);

      // Plaintext PIN is never stored
      expect(storage.data.values.any((v) => v.contains('123456')), isFalse);

      expect(await service.verifyPin('123456'), isA<PinVerifySuccess>());
      final wrong = await service.verifyPin('654321');
      expect(wrong, isA<PinVerifyWrong>());
      expect((wrong as PinVerifyWrong).attemptsRemaining, 4);
    });

    test('locks out for 30 seconds after 5 wrong PIN attempts', () async {
      final storage = _InMemorySecureStorage();
      var currentTime = DateTime.utc(2026, 11, 29, 12, 0, 0);
      final service = PinSecurityService(
        storage: storage,
        now: () => currentTime,
      );
      await service.setPin('123456');

      for (var i = 0; i < 4; i++) {
        final r = await service.verifyPin('000000');
        expect(r, isA<PinVerifyWrong>());
      }

      // 5th wrong attempt triggers 30s lockout
      final fifth = await service.verifyPin('000000');
      expect(fifth, isA<PinVerifyLockedOut>());
      expect((fifth as PinVerifyLockedOut).remaining.inSeconds, 30);

      // Even correct PIN is blocked during lockout
      currentTime = currentTime.add(const Duration(seconds: 10));
      final duringLockout = await service.verifyPin('123456');
      expect(duringLockout, isA<PinVerifyLockedOut>());
      expect((duringLockout as PinVerifyLockedOut).remaining.inSeconds, 20);

      // After 30s passes, unlock succeeds
      currentTime = currentTime.add(const Duration(seconds: 21));
      expect(await service.verifyPin('123456'), isA<PinVerifySuccess>());
    });
  });

  group('DatabaseKeyStore & DatabaseService unlock gate', () {
    test('DB key and DatabaseService throw while locked and work after unlock',
        () async {
      final storage = _InMemorySecureStorage();
      final keyStore = DatabaseKeyStore(storage: storage);
      DatabaseKeyStore.markLocked();

      expect(
        () => keyStore.getOrCreateKey(),
        throwsA(isA<StateError>()),
      );
      expect(
        () => DatabaseService.instance.database,
        throwsA(isA<StateError>()),
      );

      final lockController = AppLockController(
        closeDatabase: () async {},
        loadPolicy: () async => (autoLockMinutes: 1, biometricEnabled: true),
      );
      await lockController.unlock();

      expect(DatabaseKeyStore.isUnlocked, isTrue);
      final key = await keyStore.getOrCreateKey();
      expect(key.length, 64);

      await lockController.lock();
      expect(DatabaseKeyStore.isUnlocked, isFalse);
      expect(
        () => keyStore.getOrCreateKey(),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('BiometricAuthService', () {
    test('returns unavailable when hardware not supported', () async {
      final bio = BiometricAuthService(
        localAuth: _FakeLocalAuth(supported: false),
      );
      expect(await bio.authenticate(), BiometricResult.unavailable);
    });

    test('returns notEnrolled when no biometrics enrolled', () async {
      final bio = BiometricAuthService(
        localAuth: _FakeLocalAuth(enrolled: const []),
      );
      expect(await bio.authenticate(), BiometricResult.notEnrolled);
    });

    test('maps PlatformException LockedOut cleanly', () async {
      final bio = BiometricAuthService(
        localAuth: _FakeLocalAuth(
          errorToThrow: PlatformException(code: 'LockedOut'),
        ),
      );
      expect(await bio.authenticate(), BiometricResult.lockedOut);
    });

    test('returns success when biometric authentication succeeds', () async {
      final bio = BiometricAuthService(
        localAuth: _FakeLocalAuth(authResult: true),
      );
      expect(await bio.authenticate(), BiometricResult.success);
    });
  });

  group('PinLockScreen first-run setup', () {
    testWidgets('creates and confirms PIN then unlocks to dashboard',
        (tester) async {
      final storage = _InMemorySecureStorage();
      final pinService = PinSecurityService(storage: storage);
      final bioService = BiometricAuthService(
        localAuth: _FakeLocalAuth(supported: false),
      );

      final router = GoRouter(
        initialLocation: AppRoutes.pinLock,
        routes: [
          GoRoute(
            path: AppRoutes.pinLock,
            builder: (_, _) => const PinLockScreen(),
          ),
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, _) => const Scaffold(body: Text('DashboardUnlocked')),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pinSecurityServiceProvider.overrideWithValue(pinService),
            biometricAuthServiceProvider.overrideWithValue(bioService),
            appLockProvider.overrideWith(
              (ref) => AppLockController(
                closeDatabase: () async {},
                loadPolicy: () async =>
                    (autoLockMinutes: 1, biometricEnabled: true),
              ),
            ),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Create PIN'), findsOneWidget);

      // Enter 123456
      for (final d in ['1', '2', '3', '4', '5', '6']) {
        await tester.tap(find.text(d));
      }
      await tester.pumpAndSettle();

      expect(find.text('Confirm PIN'), findsOneWidget);

      // Confirm 123456
      for (final d in ['1', '2', '3', '4', '5', '6']) {
        await tester.tap(find.text(d));
      }
      await tester.pumpAndSettle();

      expect(await pinService.hasPin(), isTrue);
      expect(DatabaseKeyStore.isUnlocked, isTrue);
      expect(find.text('DashboardUnlocked'), findsOneWidget);
    });
  });
}
