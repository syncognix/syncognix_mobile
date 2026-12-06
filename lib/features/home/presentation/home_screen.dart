import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../../auth/providers/auth_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _newsletterController = TextEditingController();
  bool _newsletterSubmitted = false;

  @override
  void dispose() {
    _newsletterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);
    final isWide = MediaQuery.sizeOf(context).width >= 840;

    return Scaffold(
      appBar: isWide
          ? null
          : AppBar(
              title: const SyncognixWordmark(height: 22),
              actions: [
                const ThemeToggleButton(),
                TextButton(
                  onPressed: () => context.push('/start'),
                  child: Text(
                    'Start',
                    style: TextStyle(
                      color: SyncognixColors.isDark(context)
                          ? SyncognixColors.primaryGreen
                          : SyncognixColors.brandTo,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.menu_rounded),
                  tooltip: 'Explore menu',
                  onPressed: () => _showNavigationSheet(context, auth.isAuthenticated),
                ),
              ],
            ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildHero(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildPlatformsSection(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildFeaturedServices(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildExploreGrid(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildPartnershipSection(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildMetricsSection(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildDeliveryProcess(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildWrittenGuarantees(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildFaqSection(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildConsultationCta(context))),
          SliverToBoxAdapter(child: ResponsiveContent(child: _buildGlobalReachBanner(context))),
          SliverToBoxAdapter(child: _buildFooter(context, auth.isAuthenticated)),
        ],
      ),
    );
  }

  Widget _buildGlobalReachBanner(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: SyncognixCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SyncognixBadge(label: 'Connected by ambition · Built without borders'),
            const SizedBox(height: 12),
            Text(
              'Your vision. A world of possibility.',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 22),
            ),
            const SizedBox(height: 8),
            Text(
              'From your first big idea to your next global chapter. We bring web, AI, cloud, and growth together to move your business forward—wherever you call home.',
              style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 14, height: 1.5),
            ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                SyncognixBadge(label: '70+ Countries served', icon: Icons.public_rounded),
                SyncognixBadge(label: 'One team at every step', icon: Icons.groups_outlined),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);
    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? SyncognixColors.heroGlowGradient
            : SyncognixColors.lightHeroGlowGradient,
      ),
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SyncognixBadge(label: 'One accountable partner'),
          const SizedBox(height: 18),
          Text(
            'Your next move.\nMade real.',
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontSize: 36,
                  height: 1.08,
                ),
          ),
          const SizedBox(height: 14),
          Text(
            'Strategy, design, engineering, cloud, growth, and operations—one senior team moving ambitious work from first idea to measurable impact.',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: SyncognixColors.textSecondary(context),
                  fontSize: 15.5,
                ),
          ),
          const SizedBox(height: 24),
          SyncognixPrimaryButton(
            label: 'Start a Project Brief',
            icon: Icons.arrow_forward_rounded,
            fullWidth: true,
            onPressed: () => context.push('/start'),
          ),
          const SizedBox(height: 12),
          SyncognixOutlineButton(
            label: 'Explore 146 Services',
            icon: Icons.grid_view_rounded,
            fullWidth: true,
            onPressed: () => context.go('/services'),
          ),
          const SizedBox(height: 20),
          const Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              SyncognixBadge(label: 'Scope in writing', icon: Icons.verified_outlined),
              SyncognixBadge(label: 'Pricing published', icon: Icons.sell_outlined),
              SyncognixBadge(label: 'Human support', icon: Icons.support_agent_outlined),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlatformsSection(BuildContext context) {
    const tracks = [
      (
        'Build · Web & Commerce',
        '/services/web-app-development',
        ['Shopify', 'WooCommerce', 'WordPress', 'Webflow', 'Whop', 'Next.js', 'React', 'Laravel']
      ),
      (
        'Scale · Cloud & Engineering',
        '/services/cloud-devops',
        ['AWS', 'Microsoft Azure', 'Google Cloud', 'Cloudflare', 'Docker', 'Kubernetes', 'GitHub', 'Vercel']
      ),
      (
        'Grow · Growth & Creative',
        '/services/digital-marketing',
        ['Meta', 'Google', 'Google Ads', 'Analytics', 'YouTube', 'TikTok', 'Adobe', 'Figma']
      ),
      (
        'Operate · CRM & Operations',
        '/services/crm-platforms',
        ['Salesforce', 'HubSpot', 'Zapier', 'Slack', 'Twilio', 'Mailchimp', 'Zendesk', 'Notion']
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'Our partnerships',
            title: 'The platforms your team already runs on.',
            subtitle:
                '32 leading platforms across 11 connected disciplines—design, build, migrate, automate, and support.',
          ),
          const SizedBox(height: 16),
          ...tracks.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SyncognixCard(
                onTap: () => context.push(t.$2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.$1,
                            style: TextStyle(
                              color: SyncognixColors.textPrimary(context),
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            color: SyncognixColors.primaryGreen, size: 20),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: t.$3
                          .map(
                            (p) => Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: SyncognixColors.surfaceSoftBg(context),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: SyncognixColors.border(context)),
                              ),
                              child: Text(
                                p,
                                style: TextStyle(
                                  color: SyncognixColors.chipText(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturedServices(BuildContext context) {
    const featured = [
      (
        'Web & Apps',
        'From \$650 · 14 services · 42 packages',
        'Websites, stores, and mobile apps that convert.',
        '/services/web-app-development',
        Icons.devices_rounded
      ),
      (
        'AI & Automation',
        'From \$950 · 14 services · 42 packages',
        'Chatbots, agents, and workflows that save hours.',
        '/services/ai-automation',
        Icons.auto_awesome_rounded
      ),
      (
        'Branding',
        'From \$450 · 14 services · 42 packages',
        'Identity, design, and video that build trust.',
        '/services/branding-creative',
        Icons.palette_outlined
      ),
      (
        'Cloud & DevOps',
        'From \$1,450 · 9 services · 27 packages',
        'Migrations, pipelines, and managed operations.',
        '/services/cloud-devops',
        Icons.cloud_done_outlined
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: '146 services with published prices',
            title: 'From product build to day-to-day operations.',
            subtitle:
                'Compare fixed-scope packages across web, software, AI, cloud, security, growth, CRM, creative, managed IT, and business support.',
          ),
          const SizedBox(height: 16),
          ...featured.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SyncognixCard(
                onTap: () => context.push(f.$4),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: SyncognixColors.accentSoftBg(context),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(f.$5, color: SyncognixColors.brandAccent(context)),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.$2,
                            style: TextStyle(
                              color: SyncognixColors.accentLabel(context),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            f.$1,
                            style: TextStyle(
                              color: SyncognixColors.textPrimary(context),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            f.$3,
                            style: TextStyle(
                              color: SyncognixColors.textSecondary(context),
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios_rounded,
                        size: 16, color: SyncognixColors.textSecondary(context)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SyncognixOutlineButton(
            label: 'View all 146 services & prices',
            icon: Icons.explore_outlined,
            fullWidth: true,
            onPressed: () => context.go('/services'),
          ),
        ],
      ),
    );
  }

  Widget _buildExploreGrid(BuildContext context) {
    const items = [
      ('Business Solutions', 'Find a starting point for your goal', '/solutions', Icons.lightbulb_outline),
      ('Exclusive Offers', 'GMB, Website & Social bundles', '/exclusive-offers', Icons.local_offer_outlined),
      ('Engagement Plans', 'Launch, Growth & Continuity', '/plans', Icons.layers_outlined),
      ('About Syncognix', 'Remote-first senior studio', '/about', Icons.groups_outlined),
      ('How We Work', 'Brief, scope, milestones, launch', '/how-we-work', Icons.route_outlined),
      ('Contact Syncognix', 'Sales, offices & direct message', '/contact', Icons.mail_outline),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'Explore Syncognix',
            title: 'Everything you need to move forward.',
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth >= 720
                  ? 3
                  : (constraints.maxWidth < 300 ? 1 : 2);
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: items.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: cols,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: 136,
                ),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return SyncognixCard(
                    padding: const EdgeInsets.all(14),
                    onTap: () => context.push(item.$3),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(item.$4, color: SyncognixColors.brandAccent(context), size: 22),
                        const Spacer(),
                        Text(
                          item.$1,
                          style: TextStyle(
                            color: SyncognixColors.textPrimary(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.$2,
                          style: TextStyle(
                            color: SyncognixColors.textSecondary(context),
                            fontSize: 11.5,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPartnershipSection(BuildContext context) {
    const pillars = [
      (
        'See the whole system',
        'We connect the business goal, the human experience, and the technology behind it.'
      ),
      (
        'Build as one team',
        'Senior thinkers and makers stay close to the work—and accountable for the outcome.'
      ),
      (
        'Improve what matters',
        'Every launch is a beginning. We measure, learn, and keep making the work stronger.'
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'How the work is organized',
            title: 'The same team stays with the work.',
            subtitle:
                'Strategy does not disappear when production begins. The people making the key decisions stay involved through delivery, launch, documentation, and support.',
          ),
          const SizedBox(height: 16),
          ...pillars.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SyncognixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.$1,
                      style: TextStyle(
                        color: SyncognixColors.textPrimary(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      p.$2,
                      style: TextStyle(
                        color: SyncognixColors.textSecondary(context),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricsSection(BuildContext context) {
    const stats = [
      ('146', 'Priced services'),
      ('11', 'Connected disciplines'),
      ('70+', 'Countries served'),
      ('24/7', 'Human support'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: SyncognixCard(
        highlighted: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'THE CATALOG AT A GLANCE',
              style: TextStyle(
                color: SyncognixColors.brandAccent(context),
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '146 services. Prices included.',
              style: TextStyle(
                color: SyncognixColors.textPrimary(context),
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            LayoutBuilder(
              builder: (context, constraints) {
                final cols = constraints.maxWidth >= 680 ? 4 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: stats.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    mainAxisExtent: 86,
                  ),
                  itemBuilder: (context, i) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: SyncognixColors.cardBg(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: SyncognixColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            stats[i].$1,
                            style: TextStyle(
                              color: SyncognixColors.brandAccent(context),
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stats[i].$2,
                          style: TextStyle(
                            color: SyncognixColors.textSecondary(context),
                            fontSize: 11.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryProcess(BuildContext context) {
    const steps = [
      ('01', 'Understand the real challenge', 'We listen deeply, align on what success means, and turn ambiguity into a clear point of view.'),
      ('02', 'Shape one confident direction', 'Strategy, experience, technology, scope, and investment become one practical roadmap.'),
      ('03', 'Make in the open', 'You see the work taking shape in focused sprints, with frequent demos and honest decisions.'),
      ('04', 'Launch. Learn. Evolve.', 'We stay close after release—optimizing performance, supporting your team, and building what comes next.'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'A clear way forward',
            title: 'Progress you can see and feel.',
            subtitle:
                'Your team sees the scope, open decisions, working demos, and next actions throughout delivery.',
          ),
          const SizedBox(height: 16),
          ...steps.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SyncognixCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.$1,
                      style: const TextStyle(
                        color: SyncognixColors.primaryGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 18,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.$2,
                            style: TextStyle(
                              color: SyncognixColors.textPrimary(context),
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.$3,
                            style: TextStyle(
                              color: SyncognixColors.textSecondary(context),
                              fontSize: 13.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWrittenGuarantees(BuildContext context) {
    const guarantees = [
      ('Scope and ownership', 'Deliverables, exclusions, milestones, and named owners are confirmed in writing before production begins.'),
      ('Price and payment', 'Package prices are published online. Any change that affects cost is discussed and approved before the work moves.'),
      ('Reviews and decisions', 'Working demos, open questions, decisions, and next actions stay visible throughout delivery.'),
      ('Launch and support', 'Access, documentation, training, post-launch coverage, and support routes are part of the handoff plan.'),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'Before the work begins',
            title: 'What we put in writing.',
          ),
          const SizedBox(height: 14),
          ...guarantees.map(
            (g) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SyncognixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.check_circle_outline,
                            size: 18, color: SyncognixColors.primaryGreen),
                        const SizedBox(width: 8),
                        Text(
                          g.$1,
                          style: TextStyle(
                            color: SyncognixColors.textPrimary(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      g.$2,
                      style: TextStyle(
                        color: SyncognixColors.textSecondary(context),
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFaqSection(BuildContext context) {
    const faqs = [
      (
        'What services does Syncognix offer?',
        'Syncognix offers 146 specialized services across eleven connected disciplines: web and app development, software engineering, AI and automation, cloud and DevOps, hosting and domains, cybersecurity, digital marketing, CRM platforms, branding and creative, managed IT, and virtual assistants and business support.'
      ),
      (
        'How much does it cost to work with Syncognix?',
        'Individual service packages start at USD \$350, and ongoing engagement plans start at USD \$850 per month. When the published price is a starting estimate, we confirm the scope and final quote before payment.'
      ),
      (
        'How do I get started with Syncognix?',
        'Start with the guided project brief. It adapts to your business need, captures your desired outcome, current stage, timing, and investment range. If a strategy session is useful, the USD \$150 fee is credited toward any package you start within 30 days.'
      ),
      (
        'Why is the first consultation paid instead of free?',
        'Because the session is paid, it has to be valuable on its own. You get real advice and real numbers instead of a sales pitch. If you start a package within 30 days, the fee is credited back.'
      ),
      (
        'Where is Syncognix located, and do you work internationally?',
        'Syncognix is a remote-first studio built to collaborate across regions and time zones, serving 70+ countries with US offices in Sheridan (WY), Milton (DE), and Hillside (NJ).'
      ),
      (
        'Do you provide support after a project launches?',
        'Post-launch support depends on the package and written scope. The Continuity plan covers ongoing maintenance, monitoring, and improvements.'
      ),
    ];

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'Clarity from day one',
            title: 'Good questions deserve straight answers.',
          ),
          const SizedBox(height: 14),
          ...faqs.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SyncognixCard(
                padding: EdgeInsets.zero,
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  iconColor: SyncognixColors.brandAccent(context),
                  collapsedIconColor: SyncognixColors.textSecondary(context),
                  title: Text(
                    f.$1,
                    style: TextStyle(
                      color: SyncognixColors.textPrimary(context),
                      fontWeight: FontWeight.w600,
                      fontSize: 14.5,
                    ),
                  ),
                  children: [
                    Text(
                      f.$2,
                      style: TextStyle(
                        color: SyncognixColors.textSecondary(context),
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsultationCta(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: SyncognixCard(
        highlighted: true,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SyncognixBadge(label: 'Senior strategy · 45 min · Written next steps'),
            const SizedBox(height: 14),
            Text(
              'Tell us what needs to change.',
              style: TextStyle(
                color: SyncognixColors.textPrimary(context),
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Share the outcome, timing, constraints, and what already exists. Your USD \$150 consultation is credited when a package starts within 30 days.',
              style: TextStyle(
                color: SyncognixColors.textSecondary(context),
                fontSize: 14,
                height: 1.5,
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
    );
  }

  Widget _buildFooter(BuildContext context, bool isAuthenticated) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 36),
      decoration: BoxDecoration(
        color: SyncognixColors.footerBg(context),
        border: Border(top: BorderSide(color: SyncognixColors.border(context))),
      ),
      child: ResponsiveContent(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SyncognixWordmark(height: 22),
          const SizedBox(height: 12),
          Text(
            'Websites, software, AI workflows, cloud, growth, and business operations—planned and delivered by one accountable team.',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              const SyncognixBadge(label: 'Accepting new projects'),
              ActionChip(
                backgroundColor: SyncognixColors.cardBg(context),
                side: BorderSide(color: SyncognixColors.border(context)),
                label: Text(
                  isAuthenticated ? 'Open Client Portal' : 'Existing client · Sign in',
                  style: TextStyle(color: SyncognixColors.textPrimary(context), fontSize: 12),
                ),
                onPressed: () => context.go(isAuthenticated ? '/projects' : '/auth/login'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Stay in the loop',
            style: TextStyle(
              color: SyncognixColors.textPrimary(context),
              fontWeight: FontWeight.w700,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _newsletterController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Your email address',
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SyncognixPrimaryButton(
                label: _newsletterSubmitted ? 'Saved' : 'Join',
                onPressed: () async {
                  final email = _newsletterController.text.trim();
                  if (!AppServices.isValidEmail(email)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please enter a valid email address.')),
                    );
                    return;
                  }
                  final client = AppServices.instance.supabase;
                  if (client != null) {
                    try {
                      await client.from('newsletter_subscribers').upsert(
                        {'email': email},
                        onConflict: 'email',
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppServices.friendlyErrorMessage(
                              e,
                              fallback: 'Could not subscribe right now. Please try again.',
                            ),
                          ),
                        ),
                      );
                      return;
                    }
                  }
                  if (!context.mounted) return;
                  setState(() => _newsletterSubmitted = true);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Subscribed to Syncognix updates!')),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(),
          const SizedBox(height: 14),
          Text(
            'United States Offices',
            style: TextStyle(
              color: SyncognixColors.textPrimary(context),
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'HQ: 30 N Gould St, Suite 64751, Sheridan, WY 82801\n'
            'Delaware: 100 Business Park Ln, Milton, DE 19968\n'
            'New Jersey: 473 Mundet Place, Hillside, NJ 07205',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 12.5, height: 1.6),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _FooterLink('contact@syncognix.com', () => AppServices.instance.openExternalUrl('mailto:${AppConfig.contactEmail}')),
              _FooterLink('+1 (307) 445-3735', () => AppServices.instance.openExternalUrl('tel:${AppConfig.phoneDial}')),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Online card payments are securely processed by Whop. Visa · Mastercard · Amex · Discover · Apple Pay · Google Pay.',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 11.5),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: [
              _FooterLink('Privacy', () => context.push('/legal/privacy')),
              _FooterLink('Terms', () => context.push('/legal/terms')),
              _FooterLink('Return Policy', () => context.push('/legal/refunds')),
              _FooterLink('EULA', () => context.push('/legal/eula')),
              _FooterLink('Service Delivery', () => context.push('/legal/delivery')),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '© 2026 Syncognix. All rights reserved. Innovate · Transform · Thrive',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 11.5),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(16),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: SyncognixWordmark(height: 20),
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
              isAuthenticated ? 'Client Portal Dashboard' : 'Client Portal Sign In',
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
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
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
      title: Text(title, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w500)),
      trailing: Icon(Icons.chevron_right_rounded, color: SyncognixColors.textSecondary(context), size: 18),
      onTap: onTap,
    );
  }
}
