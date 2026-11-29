import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/firebase_options.dart';
import 'package:trazo/presentation/theme/app_colors.dart';
import 'package:trazo/presentation/theme/app_theme.dart';
import 'package:trazo/services/app_lock_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Firebase is optional until configured; local PIN & SQLCipher still work.
  }

  runApp(
    const ProviderScope(
      child: TrazoApp(),
    ),
  );
}

/// Root widget for the Trazo expense tracker.
class TrazoApp extends ConsumerStatefulWidget {
  const TrazoApp({super.key});

  @override
  ConsumerState<TrazoApp> createState() => _TrazoAppState();
}

class _TrazoAppState extends ConsumerState<TrazoApp>
    with WidgetsBindingObserver {
  bool _showPrivacyShield = false;
  DateTime? _backgroundedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final lockState = ref.read(appLockProvider);
    final lockCtrl = ref.read(appLockProvider.notifier);

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        if (!lockState.isBiometricPromptActive) {
          setState(() => _showPrivacyShield = true);
        }
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        if (!lockState.isBiometricPromptActive) {
          setState(() => _showPrivacyShield = true);
          if (lockState.isUnlocked) {
            _backgroundedAt ??= DateTime.now();
            if (lockState.autoLockMinutes <= 0) {
              lockCtrl.lock();
            }
          }
        }
      case AppLifecycleState.resumed:
        if (_showPrivacyShield) {
          setState(() => _showPrivacyShield = false);
        }
        final bgAt = _backgroundedAt;
        _backgroundedAt = null;
        if (bgAt != null && !lockState.isBiometricPromptActive) {
          final elapsed = DateTime.now().difference(bgAt);
          final threshold = Duration(minutes: lockState.autoLockMinutes);
          if (lockState.autoLockMinutes <= 0 || elapsed >= threshold) {
            lockCtrl.lock();
            ref.read(appRouterProvider).go(AppRoutes.pinLock);
          } else {
            lockCtrl.recordUserActivity();
          }
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    ref.read(appLockProvider.notifier).onAutoLocked = () {
      router.go(AppRoutes.pinLock);
    };

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) =>
          ref.read(appLockProvider.notifier).recordUserActivity(),
      onPointerMove: (_) =>
          ref.read(appLockProvider.notifier).recordUserActivity(),
      child: MaterialApp.router(
        title: 'Trazo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        routerConfig: router,
        builder: (context, child) {
          return Stack(
            children: [
              child ?? const SizedBox.shrink(),
              if (_showPrivacyShield)
                const Positioned.fill(
                  child: ColoredBox(
                    color: AppColors.primaryGreenDark,
                    child: Center(
                      child: Icon(
                        Icons.lock_outline,
                        size: 56,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
