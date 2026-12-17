import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/right_side_drawer.dart';
import '../../../core/widgets/syncognix_motion.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../../../core/widgets/syncpulse_hero_card.dart';
import '../../auth/providers/auth_provider.dart';
import '../../services/data/services_repository.dart';
import '../../../core/widgets/glass_art.dart';
import '../../syncpulse/syncpulse_agent.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  static const _partnersRowOne = [
    PartnerBrandItem('Shopify', 'shopify'),
    PartnerBrandItem('AWS', 'aws'),
    PartnerBrandItem('Figma', 'figma'),
    PartnerBrandItem('React', 'react'),
    PartnerBrandItem('Next.js', 'nextjs'),
    PartnerBrandItem('Google Cloud', 'google-cloud'),
    PartnerBrandItem('Meta', 'meta'),
    PartnerBrandItem('Vercel', 'vercel'),
    PartnerBrandItem('Cloudflare', 'cloudflare'),
    PartnerBrandItem('Docker', 'docker'),
    PartnerBrandItem('Kubernetes', 'kubernetes'),
    PartnerBrandItem('Adobe', 'adobe'),
    PartnerBrandItem('Webflow', 'webflow'),
    PartnerBrandItem('Laravel', 'laravel'),
    PartnerBrandItem('GitHub', 'github'),
  ];

  static const _partnersRowTwo = [
    PartnerBrandItem('Salesforce', 'salesforce'),
    PartnerBrandItem('HubSpot', 'hubspot'),
    PartnerBrandItem('Azure', 'azure'),
    PartnerBrandItem('Google', 'google'),
    PartnerBrandItem('Google Ads', 'google-ads'),
    PartnerBrandItem('Analytics', 'google-analytics'),
    PartnerBrandItem('WordPress', 'wordpress'),
    PartnerBrandItem('WooCommerce', 'woocommerce'),
    PartnerBrandItem('Slack', 'slack'),
    PartnerBrandItem('Notion', 'notion'),
    PartnerBrandItem('Zapier', 'zapier'),
    PartnerBrandItem('Twilio', 'twilio'),
    PartnerBrandItem('Zendesk', 'zendesk'),
    PartnerBrandItem('Mailchimp', 'mailchimp'),
    PartnerBrandItem('YouTube', 'youtube'),
    PartnerBrandItem('TikTok', 'tiktok'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final signedIn = ref.watch(authProvider.select((a) => a.isAuthenticated));
    final catalog = ref.watch(servicesCatalogProvider);
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        toolbarHeight: 62,
        title: const SyncognixWordmark(height: 28),
        actions: [
          const SyncPulseFloatingButton(),
          const ThemeToggleButton(),
          IconButton(
              tooltip: 'Explore menu',
              onPressed: () => _showNavigationSheet(context, ref, signedIn),
              icon: const Icon(Icons.menu_rounded)),
          const SizedBox(width: 6),
        ],
      ),
      body: ResponsiveContent(
          maxWidth: 1020,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              SyncPulseHeroCard(
                  onLaunchSyncPulse: () => showSyncPulseDrawer(context, ref)),
              Padding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
                  child: Row(children: [
                    Expanded(
                        child: Text('Explore services',
                            style: Theme.of(context).textTheme.titleLarge)),
                    TextButton(
                        onPressed: () => context.go('/services'),
                        child: const Text('View all')),
                  ])),
              catalog.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => SyncognixErrorCard(
                    message: 'Unable to load services.',
                    onRetry: () => ref.invalidate(servicesCatalogProvider)),
                data: (data) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: LayoutBuilder(builder: (context, box) {
                      final cols = box.maxWidth >= 820
                          ? 4
                          : box.maxWidth >= 560
                              ? 3
                              : 2;
                      final tileWidth = (box.maxWidth - 12 * (cols - 1)) / cols;
                      return Wrap(spacing: 12, runSpacing: 12, children: [
                        for (final item in data.categories.take(4))
                          SizedBox(
                              width: tileWidth,
                              child: SyncognixCard(
                                padding:
                                    const EdgeInsets.fromLTRB(14, 8, 12, 14),
                                onTap: () =>
                                    context.push('/services/${item.slug}'),
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Expanded(
                                                child: Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: GlassArt(item.slug,
                                                        size: 78))),
                                            Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 9),
                                                child: Icon(
                                                    Icons.north_east_rounded,
                                                    color: SyncognixColors
                                                        .textSecondary(context),
                                                    size: 17)),
                                          ]),
                                      const SizedBox(height: 4),
                                      Text(item.shortTitle,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w700)),
                                    ]),
                              )),
                      ]);
                    })),
              ),
              const SizedBox(height: 18),
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SyncognixOutlineButton(
                    icon: Icons.search_rounded,
                    label: 'Search services & pricing',
                    fullWidth: true,
                    onPressed: () => context.go('/services'),
                  )),
              Padding(
                  padding: const EdgeInsets.fromLTRB(20, 36, 20, 16),
                  child: Text('Platforms we work with',
                      style: Theme.of(context).textTheme.titleLarge)),
              const DualPartnerMarquee(
                  rowOne: _partnersRowOne, rowTwo: _partnersRowTwo),
              Padding(
                  padding: const EdgeInsets.fromLTRB(20, 36, 20, 14),
                  child: Text('Working with us',
                      style: Theme.of(context).textTheme.titleLarge)),
              Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SyncognixCard(
                      padding: EdgeInsets.zero,
                      child: Column(children: [
                        _NavTile(Icons.route_outlined, 'How we work',
                            () => context.push('/how-we-work')),
                        _NavTile(Icons.layers_outlined, 'Engagement plans',
                            () => context.push('/plans')),
                        _NavTile(Icons.local_offer_outlined, 'Exclusive offers',
                            () => context.push('/exclusive-offers')),
                        _NavTile(Icons.lightbulb_outline, 'Business solutions',
                            () => context.push('/solutions')),
                        _NavTile(Icons.groups_outlined, 'About Syncognix',
                            () => context.push('/about')),
                        _NavTile(Icons.mail_outline, 'Contact us',
                            () => context.push('/contact')),
                      ]))),
              const SizedBox(height: 16),
              Wrap(alignment: WrapAlignment.center, children: [
                TextButton(
                    onPressed: () => signedIn
                        ? context.go('/projects')
                        : context.push('/auth/login'),
                    child: Text(signedIn ? 'My projects' : 'Client sign in')),
                TextButton(
                    onPressed: () => context.push('/legal/privacy'),
                    child: const Text('Privacy')),
                TextButton(
                    onPressed: () => context.push('/legal/terms'),
                    child: const Text('Terms')),
              ]),
            ],
          )),
    );
  }

  void _showNavigationSheet(
      BuildContext context, WidgetRef ref, bool isAuthenticated) {
    showRightSideDrawer<void>(
      context: context,
      title: 'Explore Syncognix',
      subtitle: 'Studio navigation & client portal',
      leading: const SyncognixMark(size: 32, showContainer: true),
      builder: (ctx) => ListView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
        children: [
          _NavTile(Icons.auto_awesome_rounded, 'Ask SyncPulse AI', () {
            Navigator.pop(ctx);
            showSyncPulseDrawer(context, ref);
          }),
          const Divider(height: 20),
          _NavTile(Icons.grid_view_rounded, 'Services & Pricing', () {
            Navigator.pop(ctx);
            context.go('/services');
          }),
          _NavTile(Icons.lightbulb_outline, 'Business Solutions', () {
            Navigator.pop(ctx);
            context.push('/solutions');
          }),
          _NavTile(Icons.local_offer_outlined, 'Exclusive Offers', () {
            Navigator.pop(ctx);
            context.push('/exclusive-offers');
          }),
          _NavTile(Icons.layers_outlined, 'Engagement Plans', () {
            Navigator.pop(ctx);
            context.push('/plans');
          }),
          _NavTile(Icons.groups_outlined, 'About Syncognix', () {
            Navigator.pop(ctx);
            context.push('/about');
          }),
          _NavTile(Icons.route_outlined, 'How We Work', () {
            Navigator.pop(ctx);
            context.push('/how-we-work');
          }),
          _NavTile(Icons.mail_outline, 'Contact Syncognix', () {
            Navigator.pop(ctx);
            context.push('/contact');
          }),
          _NavTile(Icons.rocket_launch_outlined, 'Start a Project Brief', () {
            Navigator.pop(ctx);
            context.push('/start');
          }),
          const Divider(height: 20),
          _NavTile(
            isAuthenticated ? Icons.dashboard_outlined : Icons.login_rounded,
            isAuthenticated
                ? 'Client Portal Dashboard'
                : 'Client Portal Sign In',
            () {
              Navigator.pop(ctx);
              if (isAuthenticated) {
                context.go('/projects');
              } else {
                context.push('/auth/login');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  const _NavTile(this.icon, this.title, this.onTap);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading:
          Icon(icon, color: SyncognixColors.brandAccent(context), size: 22),
      title: Text(
        title,
        style: TextStyle(
          color: SyncognixColors.textPrimary(context),
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: SyncognixColors.textSecondary(context),
        size: 18,
      ),
      onTap: onTap,
    );
  }
}
