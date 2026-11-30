import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Lightweight identity user representation.
class AuthUser {
  const AuthUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoUrl,
    this.emailVerified = true,
  });

  factory AuthUser.fromFirebaseUser(User user) {
    return AuthUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      photoUrl: user.photoURL,
      emailVerified: user.emailVerified,
    );
  }

  final String uid;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final bool emailVerified;
}

/// Outcome of an authentication attempt.
sealed class AuthResult {
  const AuthResult();
}

class AuthSuccess extends AuthResult {
  const AuthSuccess(this.user);
  final AuthUser user;
}

class AuthNeedsVerification extends AuthResult {
  const AuthNeedsVerification(
    this.user, [
    this.message =
        'Verification email sent. Please verify your email, then sign in.',
  ]);
  final AuthUser user;
  final String message;
}

class AuthCancelled extends AuthResult {
  const AuthCancelled([
    this.message = 'Sign-in was cancelled. You can try again or use Biometric / PIN.',
  ]);
  final String message;
}

class AuthFailure extends AuthResult {
  const AuthFailure(this.message);
  final String message;
}

/// Handles Firebase Authentication (Email/Password and Google Sign-In).
class AuthService {
  AuthService({
    FirebaseAuth? firebaseAuth,
    GoogleSignIn? googleSignIn,
    this.isFirebaseInitializedOverride,
  })  : _firebaseAuthOverride = firebaseAuth,
        _googleSignInOverride = googleSignIn;

  final FirebaseAuth? _firebaseAuthOverride;
  final GoogleSignIn? _googleSignInOverride;
  final bool? isFirebaseInitializedOverride;

  bool get _isFirebaseReady =>
      isFirebaseInitializedOverride ?? Firebase.apps.isNotEmpty;

  FirebaseAuth? get _auth {
    if (_firebaseAuthOverride != null) return _firebaseAuthOverride;
    if (!_isFirebaseReady) return null;
    return FirebaseAuth.instance;
  }

  GoogleSignIn get _googleSignIn =>
      _googleSignInOverride ?? GoogleSignIn();

  /// Current signed-in user, or `null` if signed out / Firebase not configured.
  AuthUser? get currentUser {
    final user = _auth?.currentUser;
    return user == null ? null : AuthUser.fromFirebaseUser(user);
  }

  /// Stream of auth state changes (emits `null` when signed out).
  Stream<AuthUser?> get authStateChanges {
    final auth = _auth;
    if (auth == null) {
      return Stream<AuthUser?>.value(null);
    }
    return auth.authStateChanges().map(
          (user) => user == null ? null : AuthUser.fromFirebaseUser(user),
        );
  }

  /// Signs in with an existing Email & Password account.
  Future<AuthResult> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final auth = _auth;
    if (auth == null) {
      return const AuthFailure(
        'Firebase is not configured yet. Please check your setup or use Biometric / PIN.',
      );
    }

    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      return const AuthFailure('Please enter both your email and password.');
    }

    try {
      final credential = await auth.signInWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        return const AuthFailure(
          'Sign-in did not return a user account. Please try again.',
        );
      }
      if (!user.emailVerified) {
        return AuthNeedsVerification(
          AuthUser.fromFirebaseUser(user),
          'Please verify your email address before signing in.',
        );
      }
      return AuthSuccess(AuthUser.fromFirebaseUser(user));
    } on SocketException {
      return const AuthFailure(
        'No internet connection. Please check your network and try again.',
      );
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseAuthException(e);
    } catch (_) {
      return const AuthFailure(
        'Something went wrong while signing in. Please try again.',
      );
    }
  }

  /// Creates a new Email & Password account and optionally sets [displayName].
  Future<AuthResult> registerWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final auth = _auth;
    if (auth == null) {
      return const AuthFailure(
        'Firebase is not configured yet. Please check your setup or use Biometric / PIN.',
      );
    }

    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      return const AuthFailure('Please enter both your email and password.');
    }

    try {
      final credential = await auth.createUserWithEmailAndPassword(
        email: trimmedEmail,
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        return const AuthFailure(
          'Account creation did not return a user. Please try again.',
        );
      }
      final trimmedName = displayName?.trim();
      if (trimmedName != null && trimmedName.isNotEmpty) {
        await user.updateDisplayName(trimmedName);
        await user.reload();
      }
      final refreshedUser = _auth?.currentUser ?? user;
      await refreshedUser.sendEmailVerification();
      return AuthNeedsVerification(AuthUser.fromFirebaseUser(refreshedUser));
    } on SocketException {
      return const AuthFailure(
        'No internet connection. Please check your network and try again.',
      );
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseAuthException(e);
    } catch (_) {
      return const AuthFailure(
        'Something went wrong while creating your account. Please try again.',
      );
    }
  }

  /// Sends a verification email to the currently signed-in user.
  Future<AuthResult> sendEmailVerification() async {
    final user = _auth?.currentUser;
    if (user == null) {
      return const AuthFailure('No signed-in user found. Please register or sign in.');
    }
    try {
      await user.sendEmailVerification();
      return AuthNeedsVerification(
        AuthUser.fromFirebaseUser(user),
        'Verification email sent to ${user.email ?? 'your email'}.',
      );
    } on SocketException {
      return const AuthFailure(
        'No internet connection. Please check your network and try again.',
      );
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseAuthException(e);
    } catch (_) {
      return const AuthFailure(
        'Could not send verification email. Please try again.',
      );
    }
  }

  /// Reloads the current Firebase user and returns `true` if `emailVerified`.
  Future<bool> checkEmailVerified() async {
    final user = _auth?.currentUser;
    if (user == null) return false;
    try {
      await user.reload();
      return (_auth?.currentUser ?? user).emailVerified;
    } catch (_) {
      return user.emailVerified;
    }
  }

  /// Sends a password reset email via Firebase Auth.
  Future<AuthResult> sendPasswordResetEmail(String email) async {
    final auth = _auth;
    if (auth == null) {
      return const AuthFailure('Firebase is not configured yet.');
    }
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      return const AuthFailure('Please enter your email address first.');
    }

    try {
      await auth.sendPasswordResetEmail(email: trimmedEmail);
      return AuthSuccess(
        AuthUser(uid: '', email: trimmedEmail),
      );
    } on SocketException {
      return const AuthFailure(
        'No internet connection. Please check your network and try again.',
      );
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseAuthException(e);
    } catch (_) {
      return const AuthFailure(
        'Could not send password reset email. Please try again.',
      );
    }
  }

  /// Launches the Google Sign-In flow and authenticates with Firebase.
  Future<AuthResult> signInWithGoogle() async {
    final auth = _auth;
    if (auth == null) {
      return const AuthFailure(
        'Google Sign-In is not configured yet. Add google-services.json or use Biometric / PIN.',
      );
    }

    try {
      if (kIsWeb) {
        final userCredential =
            await auth.signInWithPopup(GoogleAuthProvider());
        final user = userCredential.user;
        if (user == null) {
          return const AuthFailure(
            'Sign-in did not return a user account. Please try again.',
          );
        }
        return AuthSuccess(AuthUser.fromFirebaseUser(user));
      }

      final googleAccount = await _googleSignIn.signIn();
      if (googleAccount == null) {
        return const AuthCancelled();
      }

      final googleAuth = await googleAccount.authentication;
      if (googleAuth.idToken == null && googleAuth.accessToken == null) {
        return const AuthFailure(
          'Could not retrieve Google credentials. Please try again.',
        );
      }

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await auth.signInWithCredential(credential);
      final user = userCredential.user;
      if (user == null) {
        return const AuthFailure(
          'Sign-in did not return a user account. Please try again.',
        );
      }

      return AuthSuccess(AuthUser.fromFirebaseUser(user));
    } on SocketException {
      return const AuthFailure(
        'No internet connection. Please check your network and try again.',
      );
    } on FirebaseAuthException catch (e) {
      return _mapFirebaseAuthException(e);
    } on PlatformException catch (e) {
      return _mapPlatformException(e);
    } catch (_) {
      return const AuthFailure(
        'Something went wrong while signing in. Please try again.',
      );
    }
  }

  /// Signs out from both Google and Firebase Auth.
  Future<void> signOut() async {
    if (!kIsWeb) {
      try {
        await _googleSignIn.signOut();
      } catch (_) {
        // Ignore if GoogleSignIn was not active.
      }
    }
    try {
      await _auth?.signOut();
    } catch (_) {
      // Ignore if Firebase is not initialized.
    }
  }

  AuthResult _mapFirebaseAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return const AuthFailure(
          'No internet connection. Please check your network and try again.',
        );
      case 'invalid-email':
        return const AuthFailure('Please enter a valid email address.');
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return const AuthFailure('Invalid email or password. Please try again.');
      case 'email-already-in-use':
        return const AuthFailure(
          'An account with this email already exists. Try signing in instead.',
        );
      case 'weak-password':
        return const AuthFailure(
          'Password is too weak. Please use at least 6 characters.',
        );
      case 'user-disabled':
        return const AuthFailure(
          'This account has been disabled. Please try another account.',
        );
      case 'account-exists-with-different-credential':
        return const AuthFailure(
          'An account already exists with a different sign-in method.',
        );
      case 'operation-not-allowed':
        return const AuthFailure(
          'This sign-in method is not enabled in Firebase Console yet.',
        );
      case 'too-many-requests':
        return const AuthFailure(
          'Too many attempts. Please wait a moment and try again.',
        );
      default:
        return AuthFailure(
          e.message?.isNotEmpty == true
              ? 'Sign-in failed: ${e.message}'
              : 'Unable to sign in right now. Please try again.',
        );
    }
  }

  AuthResult _mapPlatformException(PlatformException e) {
    final code = e.code.toLowerCase();
    if (code.contains('cancel')) {
      return const AuthCancelled();
    }
    if (code.contains('network')) {
      return const AuthFailure(
        'No internet connection. Please check your network and try again.',
      );
    }
    if (code == 'sign_in_failed') {
      return const AuthFailure(
        'Google Sign-In failed. Check your internet connection and Firebase SHA-1 fingerprint.',
      );
    }
    return const AuthFailure(
      'Unable to complete Google Sign-In. Please try again.',
    );
  }
}
