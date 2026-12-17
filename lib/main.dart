import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/services/google_play_billing_service.dart';
import 'features/auth/presentation/session_lock.dart';
import 'core/theme/syncognix_theme.dart';
import 'core/theme/theme_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: SyncognixApp()));
}

class SyncognixApp extends ConsumerWidget {
  const SyncognixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(playBillingProvider.notifier);
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Syncognix',
      debugShowCheckedModeBanner: false,
      theme: SyncognixTheme.lightTheme,
      darkTheme: SyncognixTheme.darkTheme,
      themeMode: themeMode,
      builder: (context, child) => SessionLock(child: child!),
      themeAnimationDuration: const Duration(milliseconds: 250),
      themeAnimationCurve: Curves.easeInOutCubic,
      routerConfig: router,
    );
  }
}
