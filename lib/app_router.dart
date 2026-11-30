import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trazo/presentation/screens/add_bill_screen.dart';
import 'package:trazo/presentation/screens/bills_list_screen.dart';
import 'package:trazo/presentation/screens/dashboard_screen.dart';
import 'package:trazo/presentation/screens/email_verification_screen.dart';
import 'package:trazo/presentation/screens/google_sign_in_screen.dart';
import 'package:trazo/presentation/screens/import_screenshot_screen.dart';
import 'package:trazo/presentation/screens/insights_screen.dart';
import 'package:trazo/presentation/screens/main_shell_screen.dart';
import 'package:trazo/presentation/screens/ocr_processing_screen.dart';
import 'package:trazo/presentation/screens/onboarding_screen.dart';
import 'package:trazo/presentation/screens/pin_lock_screen.dart';
import 'package:trazo/presentation/screens/review_edit_screen.dart';
import 'package:trazo/presentation/screens/settings_screen.dart';
import 'package:trazo/presentation/screens/splash_screen.dart';
import 'package:trazo/presentation/screens/transaction_details_screen.dart';
import 'package:trazo/presentation/screens/transaction_history_screen.dart';
import 'package:trazo/presentation/screens/widget_gallery_screen.dart';

/// Named route path constants for Trazo.
abstract final class AppRoutes {
  static const String root = '/';
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String signIn = '/sign-in';
  static const String verifyEmail = '/verify-email';
  static const String pinLock = '/pin-lock';

  static const String dashboard = '/home/dashboard';
  static const String transactions = '/home/transactions';
  static const String bills = '/home/bills';
  static const String insights = '/home/insights';

  static const String importScreenshot = '/import';
  static const String ocrProcessing = '/ocr-processing';
  static const String review = '/review';
  static const String transactionDetails = '/transaction/:id';
  static const String addBill = '/add-bill';
  static const String settings = '/settings';
  static const String gallery = '/gallery';
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

/// Riverpod provider exposing the app's [GoRouter] configuration.
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    // Start sequentially at Splash / Welcome screen.
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.root,
        redirect: (_, _) => AppRoutes.splash,
      ),
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        name: 'sign-in',
        builder: (_, state) => GoogleSignInScreen(
          initialMessage: state.extra is String ? state.extra as String : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        name: 'verify-email',
        builder: (_, state) => EmailVerificationScreen(
          email: state.extra is String ? state.extra as String : null,
        ),
      ),
      GoRoute(
        path: AppRoutes.pinLock,
        name: 'pin-lock',
        builder: (_, _) => const PinLockScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (_, _, child) => MainShellScreen(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            name: 'dashboard',
            builder: (_, _) => const DashboardScreen(),
          ),
          GoRoute(
            path: AppRoutes.transactions,
            name: 'transactions',
            builder: (_, _) => const TransactionHistoryScreen(),
          ),
          GoRoute(
            path: AppRoutes.bills,
            name: 'bills',
            builder: (_, _) => const BillsListScreen(),
          ),
          GoRoute(
            path: AppRoutes.insights,
            name: 'insights',
            builder: (_, _) => const InsightsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.importScreenshot,
        name: 'import',
        builder: (_, _) => const ImportScreenshotScreen(),
      ),
      GoRoute(
        path: AppRoutes.ocrProcessing,
        name: 'ocr-processing',
        builder: (_, _) => const OcrProcessingScreen(),
      ),
      GoRoute(
        path: AppRoutes.review,
        name: 'review',
        builder: (_, _) => const ReviewEditScreen(),
      ),
      GoRoute(
        path: AppRoutes.transactionDetails,
        name: 'transaction-details',
        builder: (_, state) => TransactionDetailsScreen(
          transactionId: state.pathParameters['id'] ?? '',
        ),
      ),
      GoRoute(
        path: AppRoutes.addBill,
        name: 'add-bill',
        builder: (_, _) => const AddBillScreen(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        name: 'settings',
        builder: (_, _) => const SettingsScreen(),
      ),
      GoRoute(
        path: AppRoutes.gallery,
        name: 'gallery',
        builder: (_, _) => const WidgetGalleryScreen(),
      ),
    ],
  );
});
