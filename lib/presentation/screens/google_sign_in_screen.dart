import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/data/database/database_service.dart';
import 'package:trazo/data/security/database_key_store.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_spacing.dart';
import 'package:trazo/presentation/theme/app_text_styles.dart';
import 'package:trazo/services/app_lock_provider.dart';
import 'package:trazo/services/auth_providers.dart';
import 'package:trazo/services/auth_service.dart';
import 'package:trazo/services/firestore_providers.dart';

/// 03. Authentication screen: Email/Password sign-in & registration,
/// Google Sign-In, and Biometric / PIN unlock option.
class GoogleSignInScreen extends ConsumerStatefulWidget {
  const GoogleSignInScreen({super.key, this.initialMessage});

  final String? initialMessage;

  @override
  ConsumerState<GoogleSignInScreen> createState() => _GoogleSignInScreenState();
}

class _GoogleSignInScreenState extends ConsumerState<GoogleSignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSignUpMode = false;
  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _statusMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialMessage != null) {
      _statusMessage = widget.initialMessage;
      _isError = false;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onAuthSuccess(AuthUser user) async {
    final pinService = ref.read(pinSecurityServiceProvider);
    final existingOwnerUid = await pinService.getOwnerUid();
    if (existingOwnerUid != null &&
        existingOwnerUid.isNotEmpty &&
        existingOwnerUid != user.uid) {
      if (!mounted) return;
      final eraseAndContinue = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('Different Account Detected'),
          content: const Text(
            'This device already has encrypted Trazo data for another account. Continuing with this account will erase the previous local data and encryption key.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: TextButton.styleFrom(foregroundColor: AppColors.error),
              child: const Text('Erase & Continue'),
            ),
          ],
        ),
      );

      if (eraseAndContinue != true) {
        await ref.read(authServiceProvider).signOut();
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _statusMessage = 'Sign-in cancelled to preserve existing device data.';
          _isError = false;
        });
        return;
      }

      await DatabaseService.instance.close();
      await DatabaseKeyStore().deleteKey();
      await pinService.clearOwnerAndPin();
    }

    if (user.uid.isNotEmpty) {
      await pinService.setOwnerUid(user.uid);
    }

    // Ensure Firestore profile exists (best-effort; never blocks sign-in if offline)
    try {
      await ref.read(firestoreServiceProvider).ensureUserProfile(user);
    } catch (_) {
      // Ignore if Firestore API/network isn't ready yet.
    }
    if (!mounted) return;
    setState(() => _isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Signed in as ${user.displayName ?? user.email ?? 'User'}',
        ),
        backgroundColor: AppColors.primaryGreen,
      ),
    );
    context.go(AppRoutes.pinLock);
  }

  Future<void> _handleEmailPasswordSubmit() async {
    if (_isLoading) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _isLoading = true;
      _statusMessage = null;
      _isError = false;
    });

    final authService = ref.read(authServiceProvider);
    final result = _isSignUpMode
        ? await authService.registerWithEmailAndPassword(
            email: _emailController.text,
            password: _passwordController.text,
            displayName: _nameController.text,
          )
        : await authService.signInWithEmailAndPassword(
            email: _emailController.text,
            password: _passwordController.text,
          );

    if (!mounted) return;
    switch (result) {
      case AuthSuccess(:final user):
        await _onAuthSuccess(user);
      case AuthNeedsVerification(:final user):
        setState(() => _isLoading = false);
        context.go(AppRoutes.verifyEmail, extra: user.email);
      case AuthCancelled(:final message):
        setState(() {
          _isLoading = false;
          _statusMessage = message;
          _isError = false;
        });
      case AuthFailure(:final message):
        setState(() {
          _isLoading = false;
          _statusMessage = message;
          _isError = true;
        });
    }
  }

  Future<void> _handleForgotPassword() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _statusMessage = null;
      _isError = false;
    });

    final result = await ref
        .read(authServiceProvider)
        .sendPasswordResetEmail(_emailController.text);
    if (!mounted) return;

    switch (result) {
      case AuthSuccess(:final user):
        setState(() {
          _isLoading = false;
          _statusMessage =
              'Password reset email sent to ${user.email}. Check your inbox.';
          _isError = false;
        });
      case AuthNeedsVerification(:final message):
      case AuthCancelled(:final message):
        setState(() {
          _isLoading = false;
          _statusMessage = message;
          _isError = false;
        });
      case AuthFailure(:final message):
        setState(() {
          _isLoading = false;
          _statusMessage = message;
          _isError = true;
        });
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _statusMessage = null;
      _isError = false;
    });

    final result = await ref.read(authServiceProvider).signInWithGoogle();
    if (!mounted) return;

    switch (result) {
      case AuthSuccess(:final user):
        await _onAuthSuccess(user);
      case AuthNeedsVerification(:final user):
        setState(() => _isLoading = false);
        context.go(AppRoutes.verifyEmail, extra: user.email);
      case AuthCancelled(:final message):
        setState(() {
          _isLoading = false;
          _statusMessage = message;
          _isError = false;
        });
      case AuthFailure(:final message):
        setState(() {
          _isLoading = false;
          _statusMessage = message;
          _isError = true;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authUser = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xxl,
            vertical: AppSpacing.xl,
          ),
          child: Column(
            children: [
              const SizedBox(height: AppSpacing.lg),
              // App / Auth badge
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.accentGreen,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.lock_person_outlined,
                  size: 32,
                  color: AppColors.primaryGreenDark,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                _isSignUpMode ? 'Create TRAZO Account' : 'Sign in to TRAZO',
                style: AppTextStyles.headingLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                authUser != null
                    ? 'Signed in as ${authUser.email ?? authUser.displayName ?? 'User'}'
                    : _isSignUpMode
                        ? 'Register with your email and password'
                        : 'Sign in with email & password or Google',
                style: AppTextStyles.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),

              if (authUser != null) ...[
                SizedBox(
                  width: double.infinity,
                  height: AppSpacing.buttonHeight,
                  child: ElevatedButton(
                    onPressed: () => context.go(AppRoutes.pinLock),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppSpacing.radiusPill,
                      ),
                    ),
                    child: Text(
                      'Continue as ${authUser.displayName?.split(' ').first ?? authUser.email ?? 'User'}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
              ] else ...[
                // Email / Password Form
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (_isSignUpMode) ...[
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Full Name (optional)',
                            prefixIcon: const Icon(Icons.person_outline),
                            border: OutlineInputBorder(
                              borderRadius: AppSpacing.radiusMd,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: 'Email',
                          prefixIcon: const Icon(Icons.email_outlined),
                          border: OutlineInputBorder(
                            borderRadius: AppSpacing.radiusMd,
                          ),
                        ),
                        validator: (value) {
                          final v = value?.trim() ?? '';
                          if (v.isEmpty || !v.contains('@')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _handleEmailPasswordSubmit(),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                          border: OutlineInputBorder(
                            borderRadius: AppSpacing.radiusMd,
                          ),
                        ),
                        validator: (value) {
                          final v = value ?? '';
                          if (v.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                if (!_isSignUpMode)
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _isLoading ? null : _handleForgotPassword,
                      child: const Text('Forgot Password?'),
                    ),
                  )
                else
                  const SizedBox(height: AppSpacing.md),

                // Primary Email/Password Submit Button
                SizedBox(
                  width: double.infinity,
                  height: AppSpacing.buttonHeight,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _handleEmailPasswordSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppSpacing.radiusPill,
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isSignUpMode ? 'Create Account' : 'Sign In',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextButton(
                  onPressed: _isLoading
                      ? null
                      : () => setState(() {
                            _isSignUpMode = !_isSignUpMode;
                            _statusMessage = null;
                          }),
                  child: Text(
                    _isSignUpMode
                        ? 'Already have an account? Sign In'
                        : "Don't have an account? Create one",
                  ),
                ),
              ],

              if (_statusMessage != null) ...[
                const SizedBox(height: AppSpacing.sm),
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
              Row(
                children: [
                  const Expanded(child: Divider(color: AppColors.divider)),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Text('or', style: AppTextStyles.bodySmall),
                  ),
                  const Expanded(child: Divider(color: AppColors.divider)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Continue with Google button
              SizedBox(
                width: double.infinity,
                height: AppSpacing.buttonHeight,
                child: OutlinedButton(
                  onPressed: _isLoading ? null : _handleGoogleSignIn,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.border, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: AppSpacing.radiusPill,
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _GoogleGLogo(size: 22),
                      SizedBox(width: AppSpacing.sm),
                      Text(
                        'Continue with Google',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Use Biometric or PIN card button
              InkWell(
                onTap: _isLoading ? null : () => context.go(AppRoutes.pinLock),
                borderRadius: AppSpacing.radiusLg,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.lg,
                    horizontal: AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: AppSpacing.radiusLg,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.fingerprint,
                        size: 28,
                        color: AppColors.primaryGreenDark,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        'Use Biometric or PIN',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.primaryGreenDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Crisp vector-style Google "G" mark using CustomPaint.
class _GoogleGLogo extends StatelessWidget {
  const _GoogleGLogo({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _GoogleGPainter(),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    paint.color = const Color(0xFFEA4335);
    canvas.drawArc(rect, -2.5, 1.9, false, paint);

    paint.color = const Color(0xFFFBBC05);
    canvas.drawArc(rect, 2.5, 1.3, false, paint);

    paint.color = const Color(0xFF34A853);
    canvas.drawArc(rect, 0.85, 1.65, false, paint);

    paint.color = const Color(0xFF4285F4);
    canvas.drawArc(rect, -0.05, 0.92, false, paint);

    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    final centerY = size.height / 2;
    canvas.drawLine(
      Offset(size.width * 0.5, centerY),
      Offset(size.width - stroke * 0.1, centerY),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
