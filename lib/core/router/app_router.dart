import '../../features/syncpulse/syncpulse_agent.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_screens.dart';
import '../../features/auth/providers/auth_provider.dart';
import '../../features/admin/admin_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/portal/data/portal_repository.dart';
import '../../features/portal/presentation/portal_screens.dart';
import '../../features/public_pages/presentation/about_and_process_screens.dart';
import '../../features/public_pages/presentation/contact_and_brief_screens.dart';
import '../../features/public_pages/presentation/offers_and_plans_screens.dart';
import '../../features/services/presentation/category_services_screen.dart';
import '../../features/services/presentation/service_detail_screen.dart';
import '../../features/services/presentation/services_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../services/app_services.dart';
import '../widgets/liquid_glass_nav_bar.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      if (!state.uri.path.startsWith('/portal/')) return null;
      final services = AppServices.instance;
      String? destination() =>
          services.api.isAuthenticated ? null : '/auth/login';
      if (services.isReady) return destination();
      return services.initialize().then((_) => destination());
    },
    errorBuilder: (context, _) => Scaffold(
        appBar: AppBar(title: const Text('Page unavailable')),
        body: Center(
            child: FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Go home')))),
    routes: [
      GoRoute(
          path: '/portal/admin',
          redirect: (_, __) =>
              AppServices.instance.api.currentUser?.role == 'admin'
                  ? null
                  : '/projects',
          builder: (_, __) => const AdminScreen()),
      GoRoute(
          path: '/syncpulse',
          builder: (_, state) => SyncPulsePage(
              initialPrompt:
                  state.extra is String ? state.extra as String : null)),
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => CustomTransitionPage(
          key: state.pageKey,
          child: const SplashScreen(),
          transitionDuration: const Duration(milliseconds: 420),
          transitionsBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        ),
      ),
      GoRoute(
        path: '/login-callback',
        redirect: (_, __) => ref.read(authProvider).pendingPasswordRecovery
            ? '/auth/update-password'
            : '/projects',
      ),
      StatefulShellRoute.indexedStack(
        pageBuilder: (context, state, navigationShell) {
          return CustomTransitionPage(
            key: state.pageKey,
            child: _AppShell(navigationShell: navigationShell),
            transitionDuration: const Duration(milliseconds: 520),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              final curved = CurvedAnimation(
                parent: animation,
                curve: const Cubic(0.16, 1.0, 0.3, 1.0),
              );
              return FadeTransition(
                opacity: curved,
                child: ScaleTransition(
                  scale: Tween<double>(begin: 0.985, end: 1.0).animate(curved),
                  child: child,
                ),
              );
            },
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                  path: '/services',
                  builder: (_, __) => const ServicesScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                  path: '/projects',
                  builder: (_, __) => const ProjectsTabScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                  path: '/support',
                  builder: (_, __) => const SupportTabScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                  path: '/account',
                  builder: (_, __) => const AccountTabScreen()),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/services/:categorySlug',
        builder: (_, state) => CategoryServicesScreen(
          categorySlug: state.pathParameters['categorySlug']!,
        ),
      ),
      GoRoute(
        path: '/services/:categorySlug/:serviceSlug',
        builder: (_, state) => ServiceDetailScreen(
          categorySlug: state.pathParameters['categorySlug']!,
          serviceSlug: state.pathParameters['serviceSlug']!,
        ),
      ),
      GoRoute(path: '/about', builder: (_, __) => const AboutScreen()),
      GoRoute(
          path: '/how-we-work', builder: (_, __) => const HowWeWorkScreen()),
      GoRoute(path: '/solutions', builder: (_, __) => const SolutionsScreen()),
      GoRoute(
          path: '/plans', builder: (_, __) => const EngagementPlansScreen()),
      GoRoute(
          path: '/exclusive-offers',
          builder: (_, __) => const ExclusiveOffersScreen()),
      GoRoute(path: '/contact', builder: (_, __) => const ContactScreen()),
      GoRoute(
          path: '/start',
          builder: (_, state) => ProjectBriefScreen(
                selection: state.extra is ScopeSelection
                    ? state.extra as ScopeSelection
                    : null,
              )),
      GoRoute(
        path: '/legal/:docType',
        builder: (_, state) =>
            LegalScreen(docType: state.pathParameters['docType']!),
      ),
      GoRoute(path: '/auth/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/auth/sign-up', builder: (_, __) => const SignUpScreen()),
      GoRoute(
          path: '/auth/forgot-password',
          builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(
          path: '/auth/update-password',
          builder: (_, __) => const UpdatePasswordScreen()),
      GoRoute(
        path: '/portal/projects/:id',
        builder: (_, state) => ProjectDetailScreen(
          projectId: state.pathParameters['id']!,
          project: state.extra as PortalProject?,
        ),
      ),
      GoRoute(
          path: '/portal/documents',
          builder: (_, __) => const DocumentsScreen()),
      GoRoute(
          path: '/portal/billing', builder: (_, __) => const BillingScreen()),
      GoRoute(
          path: '/portal/notifications',
          builder: (_, __) => const NotificationsScreen()),
    ],
  );
  ref.listen(authProvider.select((auth) => auth.isAuthenticated),
      (previous, signedIn) {
    if (previous == true && !signedIn) router.go('/');
  });
  ref.onDispose(router.dispose);
  return router;
});

class _AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const _AppShell({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final rail = size.width >= 720 && size.height >= 480;
    final navigation = LiquidGlassNavBar(
      rail: rail,
      currentIndex: navigationShell.currentIndex,
      onTap: (index) {
        FocusManager.instance.primaryFocus?.unfocus();
        navigationShell.goBranch(index,
            initialLocation: index == navigationShell.currentIndex);
      },
    );
    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (popped, _) {
        if (!popped && navigationShell.currentIndex != 0) {
          navigationShell.goBranch(0);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: rail || keyboard ? null : navigation,
        body: SafeArea(
            top: false,
            bottom: false,
            child: Row(children: [
              if (rail) navigation,
              Expanded(child: navigationShell),
            ])),
      ),
    );
  }
}
