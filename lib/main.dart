import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase is optional until google-services.json is configured;
    // local Biometric/PIN and encrypted SQLite remain fully functional.
  }

  runApp(
    const ProviderScope(
      child: TrazoApp(),
    ),
  );
}

/// Root widget for the Trazo expense tracker.
class TrazoApp extends ConsumerWidget {
  const TrazoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Trazo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
