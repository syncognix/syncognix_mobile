import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/router/app_router.dart';
import 'core/services/app_services.dart';
import 'core/theme/syncognix_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppServices.instance.initialize();
  runApp(const ProviderScope(child: SyncognixApp()));
}

class SyncognixApp extends ConsumerWidget {
  const SyncognixApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Syncognix',
      debugShowCheckedModeBanner: false,
      theme: SyncognixTheme.darkTheme,
      routerConfig: router,
    );
  }
}
