import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_screens.dart';
import '../../features/auth/providers/auth_provider.dart';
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
import '../../features/syncpulse/syncpulse_agent.dart';
import '../theme/syncognix_theme.dart';
import '../widgets/liquid_glass_nav_bar.dart';
import '../widgets/syncognix_widgets.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    errorBuilder: (_, __) => const HomeScreen(),
    routes: [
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
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
              GoRoute(path: '/services', builder: (_, __) => const ServicesScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/projects', builder: (_, __) => const ProjectsTabScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/support', builder: (_, __) => const SupportTabScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: '/account', builder: (_, __) => const AccountTabScreen()),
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
      GoRoute(path: '/how-we-work', builder: (_, __) => const HowWeWorkScreen()),
      GoRoute(path: '/solutions', builder: (_, __) => const SolutionsScreen()),
      GoRoute(path: '/plans', builder: (_, __) => const EngagementPlansScreen()),
      GoRoute(path: '/exclusive-offers', builder: (_, __) => const ExclusiveOffersScreen()),
      GoRoute(path: '/contact', builder: (_, __) => const ContactScreen()),
      GoRoute(path: '/start', builder: (_, __) => const ProjectBriefScreen()),
      GoRoute(
        path: '/legal/:docType',
        builder: (_, state) => LegalScreen(docType: state.pathParameters['docType']!),
      ),
      GoRoute(path: '/auth/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/auth/sign-up', builder: (_, __) => const SignUpScreen()),
      GoRoute(path: '/auth/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/auth/update-password', builder: (_, __) => const UpdatePasswordScreen()),
      GoRoute(
        path: '/portal/projects/:id',
        builder: (_, state) => ProjectDetailScreen(
          projectId: state.pathParameters['id']!,
          project: state.extra as PortalProject?,
        ),
      ),
      GoRoute(path: '/portal/documents', builder: (_, __) => const DocumentsScreen()),
      GoRoute(path: '/portal/billing', builder: (_, __) => const BillingScreen()),
      GoRoute(path: '/portal/notifications', builder: (_, __) => const NotificationsScreen()),
    ],
  );
});

class _AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;
  const _AppShell({required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen<bool>(
      authProvider.select((s) => s.pendingPasswordRecovery),
      (prev, next) {
        if (next && prev != true && context.mounted) {
          context.push('/auth/update-password');
        }
      },
    );
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    if (isWide) {
      return Scaffold(
        body: Stack(
          children: [
            Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: SyncognixColors.navBg(context),
                    border: Border(bottom: BorderSide(color: SyncognixColors.border(context))),
                  ),
                  child: SafeArea(
                    bottom: false,
                    child: Container(
                      height: 64,
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: ResponsiveContent(
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => navigationShell.goBranch(0),
                              child: const SyncognixWordmark(height: 30),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _TopNavItem('Home', navigationShell.currentIndex == 0, () => navigationShell.goBranch(0)),
                                    _TopNavItem('Services', navigationShell.currentIndex == 1, () => navigationShell.goBranch(1)),
                                    _TopNavItem('Solutions', false, () => context.push('/solutions')),
                                    _TopNavItem('Offers', false, () => context.push('/exclusive-offers')),
                                    _TopNavItem('Plans', false, () => context.push('/plans')),
                                    _TopNavItem('Portal', navigationShell.currentIndex == 2, () => navigationShell.goBranch(2)),
                                    _TopNavItem('Support', navigationShell.currentIndex == 3, () => navigationShell.goBranch(3)),
                                    _TopNavItem('Account', navigationShell.currentIndex == 4, () => navigationShell.goBranch(4)),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const ThemeToggleButton(),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 38,
                              child: SyncognixPrimaryButton(
                                label: 'Start a Project',
                                onPressed: () => context.push('/start'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(child: navigationShell),
              ],
            ),
            const Positioned(
              right: 24,
              bottom: 24,
              child: SyncPulseFloatingButton(),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          navigationShell,
          Positioned(
            right: 16,
            bottom: 84 + MediaQuery.paddingOf(context).bottom,
            child: const SyncPulseFloatingButton(),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: LiquidGlassNavBar(
              currentIndex: navigationShell.currentIndex,
              onTap: (index) => navigationShell.goBranch(
                index,
                initialLocation: index == navigationShell.currentIndex,
              ),
              items: const [
                LiquidGlassNavItem(
                  icon: Icons.home_outlined,
                  activeIcon: Icons.home_rounded,
                  label: 'Home',
                ),
                LiquidGlassNavItem(
                  icon: Icons.grid_view_outlined,
                  activeIcon: Icons.grid_view_rounded,
                  label: 'Services',
                ),
                LiquidGlassNavItem(
                  icon: Icons.work_outline_rounded,
                  activeIcon: Icons.work_rounded,
                  label: 'Projects',
                ),
                LiquidGlassNavItem(
                  icon: Icons.support_agent_outlined,
                  activeIcon: Icons.support_agent_rounded,
                  label: 'Support',
                ),
                LiquidGlassNavItem(
                  icon: Icons.person_outline_rounded,
                  activeIcon: Icons.person_rounded,
                  label: 'Account',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopNavItem extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _TopNavItem(this.label, this.active, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: TextButton(
        onPressed: onTap,
        child: Text(
          label,
          style: TextStyle(
            color: active
                ? (SyncognixColors.isDark(context) ? SyncognixColors.primaryGreen : SyncognixColors.brandTo)
                : SyncognixColors.textPrimary(context),
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            fontSize: 13.5,
          ),
        ),
      ),
    );
  }
}
