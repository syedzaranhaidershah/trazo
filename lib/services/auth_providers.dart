import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trazo/services/auth_service.dart';

/// Provides the singleton [AuthService] instance.
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

/// Emits the current signed-in [AuthUser], or `null` when signed out.
final authStateProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});
