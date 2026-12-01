import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/auth_screens.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/portal/data/portal_repository.dart';
import '../../features/portal/presentation/portal_screens.dart';
import '../../features/public_pages/presentation/about_and_process_screens.dart';
import '../../features/public_pages/presentation/contact_and_brief_screens.dart';
import '../../features/public_pages/presentation/offers_and_plans_screens.dart';
import '../../features/services/presentation/category_services_screen.dart';
import '../../features/services/presentation/service_detail_screen.dart';
import '../../features/services/presentation/services_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return _AppShell(navigationShell: navigationShell);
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
      GoRoute(
        path: '/portal/projects/:id',
        builder: (_, state) => ProjectDetailScreen(
          projectId: state.pathParameters['id']!,
          project: state.extra as PortalProject?,
        ),
      ),
      GoRoute(path: '/portal/documents', builder: (_, __) => const DocumentsScreen()),
      GoRoute(path: '/portal/billing', builder: (_, __) => const BillingScreen()),
    ],
  );
});

class _AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;
  const _AppShell({required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Services',
          ),
          NavigationDestination(
            icon: Icon(Icons.work_outline_rounded),
            selectedIcon: Icon(Icons.work_rounded),
            label: 'Projects',
          ),
          NavigationDestination(
            icon: Icon(Icons.support_agent_outlined),
            selectedIcon: Icon(Icons.support_agent_rounded),
            label: 'Support',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}
