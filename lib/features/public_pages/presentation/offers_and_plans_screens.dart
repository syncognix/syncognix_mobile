import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/google_play_billing_service.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';

class EngagementPlansScreen extends ConsumerWidget {
  const EngagementPlansScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const plans = [
      (
        'Focused project',
        'Launch',
        'USD \$2,950 one-time',
        'A defined team and delivery path for turning a clear opportunity into a polished launch.',
        false,
        [
          'Professional website (up to 12 pages)',
          'Brand essentials (logo refinement, styles)',
          'Analytics and conversion tracking',
          'On-page SEO foundation',
          '30 days of post-launch support',
        ]
      ),
      (
        'Flexible partnership',
        'Growth',
        'USD \$1,950 /mo',
        'An embedded multidisciplinary team that adapts as priorities, learning, and opportunities evolve.',
        true,
        [
          '40 hours of blended capacity monthly',
          'Strategy, creative, and development access',
          'Prioritized delivery cycles',
          'Monthly insight and planning session',
          'Rollover of unused hours (one month)',
        ]
      ),
      (
        'Managed support',
        'Continuity',
        'USD \$850 /mo',
        'Ongoing expertise that keeps platforms secure, healthy, optimized, and ready for what comes next.',
        false,
        [
          'Proactive monitoring and maintenance',
          '8 hours of expert support monthly',
          'Security and performance reviews',
          'Quarterly improvement roadmap',
        ]
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Engagement Plans')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const _EditorialHeroCard(
            imageAsset: 'assets/images/sections/plans_clear-partnership-path.webp',
            badge: 'Ways to work together',
            headline: 'Start where you are.\nScale when ready.',
            subtitle: 'Compare Launch, Growth, and Continuity plans backed by Google Play Billing.',
          ),
          const SizedBox(height: 18),
          ...plans.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: SyncognixCard(
                highlighted: p.$5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            p.$1.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: SyncognixColors.accentLabel(context),
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (p.$5) const SyncognixBadge(label: 'Most popular'),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(p.$2, style: TextStyle(color: SyncognixColors.textPrimary(context), fontSize: 22, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(p.$3, style: TextStyle(color: SyncognixColors.brandAccent(context), fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    Text(p.$4, style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5)),
                    const SizedBox(height: 14),
                    ...p.$6.map(
                      (f) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Icon(Icons.check_circle_rounded, size: 16, color: SyncognixColors.brandAccent(context)),
                            const SizedBox(width: 8),
                            Expanded(child: Text(f, style: TextStyle(color: SyncognixColors.textPrimary(context), fontSize: 13.5))),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SyncognixPrimaryButton(
                      label: 'Start ${p.$2} via Google Play',
                      icon: Icons.shop_rounded,
                      fullWidth: true,
                      onPressed: () => showGooglePlayCheckoutSheet(
                        context,
                        ref,
                        PlayPurchaseItem(
                          productId: PlayPurchaseItem.buildProductId(
                            'syncognix_plan',
                            p.$2,
                          ),
                          fallbackTierId: p.$3.contains('/mo')
                              ? 'syncognix_sub_monthly_core'
                              : 'syncognix_plan_launch',
                          title: '${p.$2} Engagement Plan',
                          subtitle: p.$1,
                          displayPrice: p.$3,
                          isSubscription: p.$3.contains('/mo'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SyncognixOutlineButton(
            label: 'Not sure? Build a Project Brief',
            fullWidth: true,
            onPressed: () => context.push('/start'),
          ),
        ],
      ),
    );
  }
}

class ExclusiveOffersScreen extends ConsumerStatefulWidget {
  const ExclusiveOffersScreen({super.key});

  @override
  ConsumerState<ExclusiveOffersScreen> createState() =>
      _ExclusiveOffersScreenState();
}

class _ExclusiveOffersScreenState extends ConsumerState<ExclusiveOffersScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    const tabs = ['GMB Plans', 'Website Plans', 'Social Media', 'Multi-Platform', 'Bundles'];

    return Scaffold(
      appBar: AppBar(title: const Text('Exclusive Offers')),
      body: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
          const _EditorialHeroCard(
            imageAsset: 'assets/images/sections/home_about-partnership.webp',
            badge: 'Curated Bundles',
            headline: 'Exclusive Offers',
            subtitle: 'High-impact packages for local SEO, websites, social channels, and cloud.',
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: tabs.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ChoiceChip(
                label: Text(tabs[i]),
                selected: _tab == i,
                onSelected: (_) => setState(() => _tab = i),
                selectedColor: SyncognixColors.brandAccent(context),
                backgroundColor: SyncognixColors.cardBg(context),
                side: BorderSide(color: _tab == i ? SyncognixColors.brandAccent(context) : SyncognixColors.border(context)),
                labelStyle: TextStyle(
                  color: _tab == i ? SyncognixColors.onBrand(context) : SyncognixColors.chipText(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          ..._buildTabCards(context),
        ],
      ),
      ),
    );
  }

  List<Widget> _buildTabCards(BuildContext context) {
    final items = switch (_tab) {
      0 => [
          ('GMB Silver', 'USD \$399 /mo', false, ['1 profile · Guided week-1 setup', '2–3 Google Posts/week', '25+ trusted directory citations', 'Monthly geo-grid rank snapshot']),
          ('GMB Gold', 'USD \$549 /mo', true, ['1 profile · Priority 72h setup', '4–5 Google Posts/week + custom graphics', 'Done-for-you review responses + SMS/QR campaigns', 'Weekly 25-point geo-grid tracking']),
          ('GMB Diamond', 'USD \$849 /mo', false, ['Up to 3 profiles · White-glove onboarding', 'Daily posts + 75+ premium citations', 'GEO/AEO & 24/7 AI voice assistant', 'Daily 49-point geo-grid + live dashboard']),
        ],
      1 => [
          ('Launchpad', 'USD \$949 one-time', false, ['1-page high-converting site', 'Custom design + copywriting', 'GA4 + Meta Pixel + 90+ PageSpeed', 'Free 1-year hosting + SSL · Launch in 7–10 days']),
          ('Authority', 'USD \$1,939 one-time', true, ['5–8 custom pages + CMS & blog', 'Full on-page SEO + keyword mapping', 'Booking calendar + WhatsApp/chat', 'Free 1-year hosting & maintenance · 3–4 weeks']),
          ('AI Growth Engine', 'USD \$3,995 one-time', false, ['Up to 15 pages + AI chatbot & lead qualifier', 'Voice search & AEO optimization', 'CRM integration + missed-lead recovery', '90-day optimization program · 5–6 weeks']),
        ],
      2 => [
          ('Presence', 'USD \$650 /mo', false, ['2 platforms · 12 posts/month', 'Content strategy & monthly calendar', 'Business-hours comment & DM management']),
          ('Engage', 'USD \$1,250 /mo', true, ['3 platforms · 20 posts/month + Reels', 'Stories & engagement campaigns', 'Quarterly strategy refresh']),
          ('Brand Channel', 'USD \$2,450 /mo', false, ['4 platforms · 30+ posts/month', 'Custom photography direction & influencer coordination', 'Dedicated social manager']),
        ],
      3 => [
          ('Coordinated', 'USD \$1,650 /mo', false, ['3 platforms · 40 posts across channels', 'Unified strategy & centralized community management', 'Cross-platform campaign coordination & monthly call']),
          ('Omnichannel', 'USD \$2,950 /mo', true, ['4 platforms · 60+ posts across channels + video editing', 'Paid amplification management included', 'Consolidated monthly reporting & quarterly summit']),
          ('Brand Machine', 'USD \$5,950 /mo', false, ['5+ platforms including YouTube · Full creative production', 'Influencer program coordination & paid amplification', 'Dedicated brand team & quarterly strategy review']),
        ],
      _ => [
          ('Launch-Ready Digital Experience', 'USD \$2,950 one-time', false, ['Positioning & experience strategy', 'Premium UI/UX & responsive build', 'Analytics & launch support']),
          ('Brand & Growth Accelerator', 'USD \$2,450 one-time', true, ['Brand & audience clarity workshop', 'Campaign-ready creative direction', 'Content, SEO & paid growth roadmap']),
          ('Secure Cloud Foundation', 'USD \$3,950 one-time', false, ['Infrastructure & risk assessment', 'Cloud architecture & migration execution', 'Security hardening & operations runbook']),
        ],
    };

    return items
        .map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: SyncognixCard(
              highlighted: item.$3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(item.$1, style: TextStyle(color: SyncognixColors.textPrimary(context), fontSize: 18, fontWeight: FontWeight.w700)),
                      ),
                      if (item.$3) const SyncognixBadge(label: 'Most popular'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(item.$2, style: TextStyle(color: SyncognixColors.brandAccent(context), fontSize: 20, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  ...item.$4.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Icon(Icons.check_rounded, size: 16, color: SyncognixColors.brandAccent(context)),
                          const SizedBox(width: 8),
                          Expanded(child: Text(f, style: TextStyle(color: SyncognixColors.textPrimary(context), fontSize: 13.5))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SyncognixPrimaryButton(
                    label: 'Choose ${item.$1} · Google Play',
                    icon: Icons.shop_rounded,
                    fullWidth: true,
                    onPressed: () => showGooglePlayCheckoutSheet(
                      context,
                      ref,
                      PlayPurchaseItem(
                        productId: PlayPurchaseItem.buildProductId(
                          'syncognix_offer',
                          item.$1,
                        ),
                        fallbackTierId: item.$2.contains('/mo')
                            ? 'syncognix_sub_monthly_core'
                            : 'syncognix_tier_growth',
                        title: item.$1,
                        subtitle: 'Syncognix Exclusive Offer',
                        displayPrice: item.$2,
                        isSubscription: item.$2.contains('/mo'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        )
        .toList();
  }
}

class _EditorialHeroCard extends StatelessWidget {
  final String imageAsset;
  final String badge;
  final String headline;
  final String subtitle;

  const _EditorialHeroCard({
    required this.imageAsset,
    required this.badge,
    required this.headline,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        height: 186,
        width: double.infinity,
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
                    const Color(0xFF060E0B).withValues(alpha: 0.30),
                    const Color(0xFF060E0B).withValues(alpha: 0.90),
                  ],
                ),
              ),
            ),
            const Positioned(
              top: 12,
              right: 12,
              child: SyncognixMark(
                size: 32,
                showContainer: true,
                forceWhite: true,
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    badge.toUpperCase(),
                    style: const TextStyle(
                      color: SyncognixColors.mint,
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    headline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.15,
                      letterSpacing: -0.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: SyncognixColors.mist.withValues(alpha: 0.88),
                      fontSize: 12.5,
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
