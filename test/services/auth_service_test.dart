import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:trazo/presentation/screens/google_sign_in_screen.dart';
import 'package:trazo/presentation/screens/settings_screen.dart';
import 'package:trazo/services/auth_providers.dart';
import 'package:trazo/services/auth_service.dart';

// ─── Minimal test doubles ───────────────────────────────────────────────────

class _FakeGoogleSignInAuthentication implements GoogleSignInAuthentication {
  @override
  String? get accessToken => 'fake-access-token';

  @override
  String? get idToken => 'fake-id-token';

  @override
  String? get serverAuthCode => null;
}

class _FakeGoogleSignInAccount implements GoogleSignInAccount {
  @override
  String get email => 'zaran@example.com';

  @override
  String get id => 'google-123';

  @override
  String? get displayName => 'Zaran Haider';

  @override
  String? get photoUrl => null;

  @override
  String? get serverAuthCode => null;

  @override
  Future<GoogleSignInAuthentication> get authentication async =>
      _FakeGoogleSignInAuthentication();

  @override
  Future<Map<String, String>> get authHeaders async => {};

  @override
  Future<void> clearAuthCache() async {}
}

class _FakeGoogleSignIn implements GoogleSignIn {
  _FakeGoogleSignIn({
    this.accountToReturn,
    this.errorToThrow,
  });

  final GoogleSignInAccount? accountToReturn;
  final Object? errorToThrow;
  bool signOutCalled = false;

  @override
  Future<GoogleSignInAccount?> signIn() async {
    if (errorToThrow != null) throw errorToThrow!;
    return accountToReturn;
  }

  @override
  Future<GoogleSignInAccount?> signOut() async {
    signOutCalled = true;
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUser implements User {
  _FakeUser({this.verified = true});

  bool verified;
  bool verificationEmailSent = false;

  @override
  String get uid => 'uid-123';

  @override
  String? get email => 'zaran@example.com';

  @override
  String? get displayName => 'Zaran Haider';

  @override
  String? get photoURL => null;

  @override
  bool get emailVerified => verified;

  @override
  Future<void> sendEmailVerification([ActionCodeSettings? actionCodeSettings]) async {
    verificationEmailSent = true;
  }

  @override
  Future<void> reload() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserCredential implements UserCredential {
  _FakeUserCredential(this.user);

  @override
  final User? user;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeFirebaseAuth implements FirebaseAuth {
  _FakeFirebaseAuth({
    this.userToReturn,
    this.errorToThrow,
  });

  final User? userToReturn;
  final Object? errorToThrow;
  bool signOutCalled = false;
  bool passwordResetSent = false;

  @override
  User? get currentUser => userToReturn;

  @override
  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _FakeUserCredential(userToReturn);
  }

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _FakeUserCredential(userToReturn);
  }

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    return _FakeUserCredential(userToReturn);
  }

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) async {
    if (errorToThrow != null) throw errorToThrow!;
    passwordResetSent = true;
  }

  @override
  Future<void> signOut() async {
    signOutCalled = true;
  }

  @override
  Stream<User?> authStateChanges() => Stream<User?>.value(userToReturn);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _StubAuthService extends AuthService {
  _StubAuthService(this.resultToReturn)
      : super(isFirebaseInitializedOverride: true);

  final AuthResult resultToReturn;

  @override
  Future<AuthResult> signInWithGoogle() async => resultToReturn;

  @override
  Stream<AuthUser?> get authStateChanges => Stream<AuthUser?>.value(null);
}

void main() {
  group('AuthService', () {
    test('returns AuthFailure when Firebase is not configured', () async {
      final service = AuthService(isFirebaseInitializedOverride: false);
      final result = await service.signInWithGoogle();
      expect(result, isA<AuthFailure>());
      expect(
        (result as AuthFailure).message,
        contains('not configured'),
      );
    });

    test('returns AuthCancelled when user cancels Google Sign-In', () async {
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(),
        googleSignIn: _FakeGoogleSignIn(accountToReturn: null),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.signInWithGoogle();
      expect(result, isA<AuthCancelled>());
      expect((result as AuthCancelled).message, contains('cancelled'));
    });

    test('returns friendly offline AuthFailure on SocketException', () async {
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(),
        googleSignIn: _FakeGoogleSignIn(
          errorToThrow: const SocketException('No route to host'),
        ),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.signInWithGoogle();
      expect(result, isA<AuthFailure>());
      expect((result as AuthFailure).message, contains('No internet connection'));
    });

    test('returns friendly offline AuthFailure on network-request-failed', () async {
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(
          errorToThrow: FirebaseAuthException(code: 'network-request-failed'),
        ),
        googleSignIn: _FakeGoogleSignIn(
          accountToReturn: _FakeGoogleSignInAccount(),
        ),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.signInWithGoogle();
      expect(result, isA<AuthFailure>());
      expect((result as AuthFailure).message, contains('No internet connection'));
    });

    test('returns friendly AuthFailure on PlatformException sign_in_failed', () async {
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(),
        googleSignIn: _FakeGoogleSignIn(
          errorToThrow: PlatformException(code: 'sign_in_failed'),
        ),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.signInWithGoogle();
      expect(result, isA<AuthFailure>());
      expect((result as AuthFailure).message, contains('SHA-1'));
    });

    test('returns AuthSuccess with AuthUser on valid sign-in', () async {
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(userToReturn: _FakeUser()),
        googleSignIn: _FakeGoogleSignIn(
          accountToReturn: _FakeGoogleSignInAccount(),
        ),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.signInWithGoogle();
      expect(result, isA<AuthSuccess>());
      final user = (result as AuthSuccess).user;
      expect(user.uid, 'uid-123');
      expect(user.email, 'zaran@example.com');
      expect(user.displayName, 'Zaran Haider');
    });

    test('signOut signs out of both GoogleSignIn and FirebaseAuth', () async {
      final fakeGoogle = _FakeGoogleSignIn();
      final fakeFirebase = _FakeFirebaseAuth();
      final service = AuthService(
        firebaseAuth: fakeFirebase,
        googleSignIn: fakeGoogle,
        isFirebaseInitializedOverride: true,
      );

      await service.signOut();
      expect(fakeGoogle.signOutCalled, isTrue);
      expect(fakeFirebase.signOutCalled, isTrue);
    });

    test('signInWithEmailAndPassword returns AuthSuccess on valid credentials',
        () async {
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(userToReturn: _FakeUser()),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.signInWithEmailAndPassword(
        email: 'zaran@example.com',
        password: 'password123',
      );
      expect(result, isA<AuthSuccess>());
      expect((result as AuthSuccess).user.email, 'zaran@example.com');
    });

    test('signInWithEmailAndPassword maps invalid-credential to friendly message',
        () async {
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(
          errorToThrow: FirebaseAuthException(code: 'invalid-credential'),
        ),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.signInWithEmailAndPassword(
        email: 'zaran@example.com',
        password: 'wrong',
      );
      expect(result, isA<AuthFailure>());
      expect((result as AuthFailure).message, contains('Invalid email or password'));
    });

    test('registerWithEmailAndPassword maps email-already-in-use', () async {
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(
          errorToThrow: FirebaseAuthException(code: 'email-already-in-use'),
        ),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.registerWithEmailAndPassword(
        email: 'zaran@example.com',
        password: 'password123',
      );
      expect(result, isA<AuthFailure>());
      expect((result as AuthFailure).message, contains('already exists'));
    });

    test('registerWithEmailAndPassword sends verification email and returns AuthNeedsVerification',
        () async {
      final fakeUser = _FakeUser(verified: false);
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(userToReturn: fakeUser),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.registerWithEmailAndPassword(
        email: 'zaran@example.com',
        password: 'password123',
      );
      expect(result, isA<AuthNeedsVerification>());
      expect(fakeUser.verificationEmailSent, isTrue);
    });

    test('signInWithEmailAndPassword returns AuthNeedsVerification when email not verified',
        () async {
      final fakeUser = _FakeUser(verified: false);
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(userToReturn: fakeUser),
        isFirebaseInitializedOverride: true,
      );

      final result = await service.signInWithEmailAndPassword(
        email: 'zaran@example.com',
        password: 'password123',
      );
      expect(result, isA<AuthNeedsVerification>());
    });

    test('checkEmailVerified returns true when user is verified', () async {
      final fakeUser = _FakeUser(verified: true);
      final service = AuthService(
        firebaseAuth: _FakeFirebaseAuth(userToReturn: fakeUser),
        isFirebaseInitializedOverride: true,
      );

      expect(await service.checkEmailVerified(), isTrue);
    });

    test('sendPasswordResetEmail sends reset email successfully', () async {
      final fakeAuth = _FakeFirebaseAuth();
      final service = AuthService(
        firebaseAuth: fakeAuth,
        isFirebaseInitializedOverride: true,
      );

      final result = await service.sendPasswordResetEmail('zaran@example.com');
      expect(result, isA<AuthSuccess>());
      expect(fakeAuth.passwordResetSent, isTrue);
    });
  });

  group('GoogleSignInScreen & SettingsScreen auth UI', () {
    testWidgets('GoogleSignInScreen shows friendly message when cancelled',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authServiceProvider.overrideWithValue(
              _StubAuthService(const AuthCancelled()),
            ),
            authStateProvider.overrideWith((ref) => Stream.value(null)),
          ],
          child: const MaterialApp(home: GoogleSignInScreen()),
        ),
      );
      await tester.pump();

      await tester.tap(find.text('Continue with Google'));
      await tester.pump();

      expect(
        find.text(
          'Sign-in was cancelled. You can try again or use Biometric / PIN.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('SettingsScreen shows signed-in user and Sign Out button',
        (tester) async {
      const user = AuthUser(
        uid: 'uid-1',
        email: 'zaran@example.com',
        displayName: 'Zaran Haider',
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(user)),
          ],
          child: const MaterialApp(home: SettingsScreen()),
        ),
      );
      await tester.pump();

      expect(find.text('Zaran Haider'), findsOneWidget);
      expect(find.text('zaran@example.com'), findsOneWidget);
      expect(find.text('Signed in'), findsOneWidget);
      expect(find.text('Sign Out'), findsOneWidget);
    });

    testWidgets('SettingsScreen shows Local Mode when signed out',
        (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authStateProvider.overrideWith((ref) => Stream.value(null)),
          ],
          child: const MaterialApp(home: SettingsScreen()),
        ),
      );
      await tester.pump();

      expect(find.text('Local Mode'), findsOneWidget);
      expect(find.text('Sign In'), findsOneWidget);
    });
  });
}
