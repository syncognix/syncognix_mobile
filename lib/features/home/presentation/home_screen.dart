import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/liquid_sync_hero.dart';
import '../../../core/widgets/syncognix_motion.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../../services/data/services_repository.dart';
import '../../services/models/service_models.dart';

/// Syncognix V1.5 — Minimalist, Visual-First Steve Jobs Home Experience.
/// Zero walls of text: Living Liquid Sync Hero, 2-word kinetic quote,
/// full-bleed photographic service hero cards with direct links,
/// 31-partner SVG logo stream, and visual exploration deck.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final PageController _disciplinePageCtrl;
  int _activeDisciplinePage = 0;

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
  void initState() {
    super.initState();
    _disciplinePageCtrl = PageController(viewportFraction: 0.85);
  }

  @override
  void dispose() {
    _disciplinePageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final catalogAsync = ref.watch(servicesCatalogProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    return Scaffold(
      appBar: isWide
          ? null
          : AppBar(
              toolbarHeight: 62,
              titleSpacing: 18,
              title: const SyncognixWordmark(height: 30),
              actions: [
                const ThemeToggleButton(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: SpringTapScale(
                    onTap: () => context.push('/start'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: SyncognixColors.brandAccent(context)
                            .withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: SyncognixColors.brandAccent(context)
                              .withValues(alpha: 0.42),
                        ),
                      ),
                      child: Text(
                        'Start',
                        style: TextStyle(
                          color: SyncognixColors.brandAccent(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  tooltip: 'Explore menu',
                  onPressed: () =>
                      _showNavigationSheet(context, auth.isAuthenticated),
                ),
                const SizedBox(width: 4),
              ],
            ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          // 1. Living Liquid Sync Hero + 2-Word Kinetic Quote
          SliverToBoxAdapter(
            child: ResponsiveContent(
              child: LiquidSyncHero(
                onStartProject: () => context.push('/start'),
                onExploreServices: () => context.go('/services'),
              ),
            ),
          ),

          // 2. "What will you build?" — Full-Bleed Photographic Services Carousel + Direct Links
          SliverToBoxAdapter(
            child: ResponsiveContent(
              child: _buildServicesHeroShowcase(context, catalogAsync),
            ),
          ),

          // 3. Instant Intent 2x2 Visual Hero Grid
          SliverToBoxAdapter(
            child: ResponsiveContent(child: _buildQuickIntentGrid(context)),
          ),

          // 4. 31-Ecosystem Dual Infinite Official SVG Logo Marquee (Zero Text Bloat)
          SliverToBoxAdapter(
            child: ResponsiveContent(child: _buildEcosystemStrip(context)),
          ),

          // 5. Visual Discovery Deck — Photo Links to Deep Pages
          SliverToBoxAdapter(
            child: ResponsiveContent(child: _buildVisualDestinations(context)),
          ),

          // 6. Sculpted Minimalist Closing Visual CTA
          SliverToBoxAdapter(
            child: ResponsiveContent(child: _buildMinimalCta(context)),
          ),

          // 7. Compact Luxury Brand Footer (with clearance for Floating Liquid Glass Nav Bar)
          SliverToBoxAdapter(
            child: _buildCompactFooter(context, auth.isAuthenticated),
          ),
        ],
      ),
    );
  }

  /// Full-Bleed Apple Today-style Photographic Discipline Carousel (Minimal Text, Max Visual Impact)
  Widget _buildServicesHeroShowcase(
    BuildContext context,
    AsyncValue<ServicesCatalog> catalogAsync,
  ) {
    final categories =
        catalogAsync.valueOrNull?.categories ?? _fallbackCategories;

    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    'What will you build?',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 22,
                          letterSpacing: -0.5,
                        ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => context.go('/services'),
                  iconAlignment: IconAlignment.end,
                  icon: Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: SyncognixColors.brandAccent(context),
                  ),
                  label: Text(
                    'All 146',
                    style: TextStyle(
                      color: SyncognixColors.brandAccent(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 256,
            child: PageView.builder(
              controller: _disciplinePageCtrl,
              padEnds: false,
              itemCount: categories.length,
              onPageChanged: (idx) =>
                  setState(() => _activeDisciplinePage = idx),
              itemBuilder: (context, index) {
                final cat = categories[index];
                return Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 20 : 6,
                    right: index == categories.length - 1 ? 20 : 6,
                    bottom: 6,
                  ),
                  child: _HeroServiceSlideCard(
                    category: cat,
                    onTap: () => context.push('/services/${cat.slug}'),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Wrap(
              spacing: 5,
              children: List.generate(categories.length, (i) {
                final active = i == _activeDisciplinePage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 260),
                  curve: Curves.easeOutCubic,
                  width: active ? 22 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active
                        ? SyncognixColors.brandAccent(context)
                        : SyncognixColors.border(context),
                    borderRadius: BorderRadius.circular(999),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  /// 2x2 Visual Quick-Jump Hero Tiles (Pure Photo + 2-Word Label + Price + Link)
  Widget _buildQuickIntentGrid(BuildContext context) {
    const intents = [
      (
        'Web & Apps',
        'From \$650',
        'web-app-development',
      ),
      (
        'AI & Agents',
        'From \$950',
        'ai-automation',
      ),
      (
        'Brand & Design',
        'From \$450',
        'branding-creative',
      ),
      (
        'Cloud & DevOps',
        'From \$1,450',
        'cloud-devops',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cols = constraints.maxWidth >= 720 ? 4 : 2;
          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: intents.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: cols,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 132,
            ),
            itemBuilder: (context, i) {
              final item = intents[i];
              return _PhotoTileLink(
                imageAsset: categoryAssetPath(item.$3),
                title: item.$1,
                meta: item.$2,
                onTap: () => context.push('/services/${item.$3}'),
              );
            },
          );
        },
      ),
    );
  }

  /// Silky Infinite Dual Partner SVG Strip — Zero Paragraphs
  Widget _buildEcosystemStrip(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Text(
                  'BUILT ON YOUR STACK',
                  style: TextStyle(
                    color: SyncognixColors.brandAccent(context),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.3,
                  ),
                ),
                const Spacer(),
                Text(
                  '11 disciplines · 70+ countries',
                  style: TextStyle(
                    color: SyncognixColors.textSecondary(context),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const DualPartnerMarquee(
            rowOne: _partnersRowOne,
            rowTwo: _partnersRowTwo,
          ),
        ],
      ),
    );
  }

  /// Visual Destination Deck — Clean Photo Links to Plans, Offers, Global Studio, Process
  Widget _buildVisualDestinations(BuildContext context) {
    const cards = [
      (
        'Engagement Plans',
        'From \$850/mo',
        'assets/images/sections/plans_clear-partnership-path.webp',
        '/plans',
      ),
      (
        'Exclusive Offers',
        'Curated bundles',
        'assets/images/sections/home_about-partnership.webp',
        '/exclusive-offers',
      ),
      (
        'Global Studio',
        '70+ countries',
        'assets/images/v15/global_network.jpg',
        '/about',
      ),
      (
        'How We Work',
        '4 clear steps',
        'assets/images/sections/home_process-visible-progress.webp',
        '/how-we-work',
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Explore Syncognix',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontSize: 22,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 720 ? 4 : 2;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: cards.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 158,
                ),
                itemBuilder: (context, i) {
                  final c = cards[i];
                  return _PhotoTileLink(
                    imageAsset: c.$3,
                    title: c.$1,
                    meta: c.$2,
                    onTap: () => context.push(c.$4),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  /// Sculpted Minimalist Closing Visual CTA
  Widget _buildMinimalCta(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF07110D),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: SyncognixColors.primaryGreen.withValues(alpha: 0.38),
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/sections/home_cta-next-move.webp',
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF060E0B).withValues(alpha: 0.88),
                        const Color(0xFF071510).withValues(alpha: 0.72),
                      ],
                    ),
                  ),
                ),
              ),
              const Positioned(
                right: -18,
                bottom: -18,
                child: SyncognixWatermark(
                  size: 150,
                  opacity: 0.08,
                  forceWhite: true,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SyncognixMark(
                      size: 38,
                      showContainer: true,
                      glowing: true,
                      forceWhite: true,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Let’s build.',
                      style: TextStyle(
                        color: SyncognixColors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Guided brief · Google Play Billing · One team',
                      style: TextStyle(
                        color: SyncognixColors.mist.withValues(alpha: 0.84),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 18),
                    SyncognixPrimaryButton(
                      label: 'Start a Project Brief',
                      icon: Icons.rocket_launch_outlined,
                      fullWidth: true,
                      onPressed: () => context.push('/start'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Ultra-Clean Luxury Brand Footer with Bottom Clearance for Floating Liquid Glass Nav Bar
  Widget _buildCompactFooter(BuildContext context, bool isAuthenticated) {
    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.fromLTRB(20, 26, 20, 118),
      decoration: BoxDecoration(
        color: SyncognixColors.footerBg(context),
        border: Border(top: BorderSide(color: SyncognixColors.border(context))),
      ),
      child: ResponsiveContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                SyncognixWordmark(height: 34),
                Spacer(),
                SyncognixMark(size: 32, showContainer: true),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 10,
              children: [
                _FooterLink(
                  isAuthenticated ? 'Client Portal' : 'Sign In',
                  () => context.go(isAuthenticated ? '/projects' : '/auth/login'),
                ),
                _FooterLink('Solutions', () => context.push('/solutions')),
                _FooterLink('Contact', () => context.push('/contact')),
                _FooterLink('Privacy', () => context.push('/legal/privacy')),
                _FooterLink('Terms', () => context.push('/legal/terms')),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              '© 2026 Syncognix · V1.5 · In-app billing secured by Google Play',
              style: TextStyle(
                color: SyncognixColors.textSecondary(context),
                fontSize: 11.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showNavigationSheet(BuildContext context, bool isAuthenticated) {
    showModalBottomSheet(
      context: context,
      backgroundColor: SyncognixColors.cardBg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  SyncognixWordmark(height: 30),
                  Spacer(),
                  SyncognixMark(size: 32, showContainer: true),
                ],
              ),
            ),
            const Divider(),
            _NavTile(Icons.grid_view_rounded, 'Services & Pricing (146)', () {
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
            const Divider(),
            _NavTile(
              isAuthenticated ? Icons.dashboard_outlined : Icons.login_rounded,
              isAuthenticated
                  ? 'Client Portal Dashboard'
                  : 'Client Portal Sign In',
              () {
                Navigator.pop(ctx);
                context.go(isAuthenticated ? '/projects' : '/auth/login');
              },
            ),
          ],
        ),
      ),
    );
  }

  static const List<ServiceCategory> _fallbackCategories = [
    ServiceCategory(
      slug: 'web-app-development',
      title: 'Web & App Development',
      shortTitle: 'Web & Apps',
      description: 'Websites, stores, and native apps.',
      imageUrl: '',
      serviceCount: 14,
      minPrice: 650,
    ),
    ServiceCategory(
      slug: 'ai-automation',
      title: 'AI & Automation',
      shortTitle: 'AI & Automation',
      description: 'Agents, workflows, and intelligence.',
      imageUrl: '',
      serviceCount: 14,
      minPrice: 950,
    ),
    ServiceCategory(
      slug: 'branding-creative',
      title: 'Branding & Creative',
      shortTitle: 'Branding',
      description: 'Identity, systems, and motion.',
      imageUrl: '',
      serviceCount: 14,
      minPrice: 450,
    ),
    ServiceCategory(
      slug: 'cloud-devops',
      title: 'Cloud & DevOps',
      shortTitle: 'Cloud & DevOps',
      description: 'Scalable cloud & pipelines.',
      imageUrl: '',
      serviceCount: 9,
      minPrice: 1450,
    ),
  ];
}

class _HeroServiceSlideCard extends StatelessWidget {
  final ServiceCategory category;
  final VoidCallback onTap;

  const _HeroServiceSlideCard({
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpringTapScale(
      onTap: onTap,
      pressedScale: 0.972,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0A1410),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: SyncognixColors.primaryGreen.withValues(alpha: 0.30),
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                categoryAssetPath(category.slug),
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF060E0B).withValues(alpha: 0.22),
                      const Color(0xFF060E0B).withValues(alpha: 0.14),
                      const Color(0xFF060E0B).withValues(alpha: 0.90),
                    ],
                    stops: const [0.0, 0.45, 1.0],
                  ),
                ),
              ),
              Positioned(
                top: 14,
                left: 14,
                right: 14,
                child: Row(
                  children: [
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF07110D).withValues(alpha: 0.76),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: SyncognixColors.primaryGreen
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        child: Text(
                          category.minPrice > 0
                              ? 'From \$${category.minPrice}'
                              : '${category.serviceCount} services',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: SyncognixColors.accentText,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const SyncognixMark(
                      size: 32,
                      showContainer: true,
                      forceWhite: true,
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 16,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            category.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: SyncognixColors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${category.serviceCount} fixed-scope services',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color:
                                  SyncognixColors.mist.withValues(alpha: 0.85),
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: SyncognixColors.brandGradient,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: SyncognixColors.background,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoTileLink extends StatelessWidget {
  final String imageAsset;
  final String title;
  final String meta;
  final VoidCallback onTap;

  const _PhotoTileLink({
    required this.imageAsset,
    required this.title,
    required this.meta,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SpringTapScale(
      onTap: onTap,
      pressedScale: 0.968,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              imageAsset,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF07110D).withValues(alpha: 0.16),
                    const Color(0xFF07110D).withValues(alpha: 0.88),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: const Color(0xFF07110D).withValues(alpha: 0.62),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.24),
                  ),
                ),
                child: const Icon(
                  Icons.north_east_rounded,
                  size: 14,
                  color: SyncognixColors.white,
                ),
              ),
            ),
            Positioned(
              left: 14,
              right: 14,
              bottom: 13,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SyncognixColors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    meta,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: SyncognixColors.mint,
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FooterLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _FooterLink(this.label, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Text(
        label,
        style: TextStyle(
          color: SyncognixColors.accentLabel(context),
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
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
      leading: Icon(icon, color: SyncognixColors.brandAccent(context), size: 22),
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
