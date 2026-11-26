import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trazo/app_router.dart';
import 'package:trazo/presentation/theme/app_theme.dart';

void main() {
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
