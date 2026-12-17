import 'contact_and_brief_screens.dart';
import '../../../core/widgets/glass_art.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/google_play_billing_service.dart';
import '../../../core/services/play_catalog.dart';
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
        body: ResponsiveContent(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              const StudioHeader(
                slug: 'studio-steps',
                eyebrow: 'Ways to work together',
                title: 'Start where you are.\nScale when ready.',
                subtitle:
                    'Compare project scopes and recurring support. Google Play shows the final price for eligible plans.',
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
                        Wrap(
                          spacing: 12,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(p.$1,
                                style: TextStyle(
                                    color: SyncognixColors.accentLabel(context),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700)),
                            if (p.$5)
                              const SyncognixBadge(label: 'Most popular'),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(p.$2,
                            style: TextStyle(
                                color: SyncognixColors.textPrimary(context),
                                fontSize: 22,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(p.$3,
                            style: TextStyle(
                                color: SyncognixColors.brandAccent(context),
                                fontSize: 20,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text(p.$4,
                            style: TextStyle(
                                color: SyncognixColors.textSecondary(context),
                                fontSize: 13.5)),
                        const SizedBox(height: 14),
                        ...p.$6.map(
                          (f) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    size: 16,
                                    color:
                                        SyncognixColors.brandAccent(context)),
                                const SizedBox(width: 8),
                                Expanded(
                                    child: Text(f,
                                        style: TextStyle(
                                            color: SyncognixColors.textPrimary(
                                                context),
                                            fontSize: 13.5))),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        SyncognixPrimaryButton(
                          label: playOffers.containsKey(p.$2)
                              ? 'Review ${p.$2}'
                              : 'Request a quote',
                          icon: Icons.shop_rounded,
                          fullWidth: true,
                          onPressed: () => !playOffers.containsKey(p.$2)
                              ? context.push('/start',
                                  extra: ScopeSelection(
                                      scopeKeys[p.$2]!, p.$2, p.$3))
                              : showGooglePlayCheckoutSheet(
                                  context,
                                  ref,
                                  PlayPurchaseItem(
                                    productId: playOffers[p.$2]!,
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
              for (final item in additionalScopes)
                Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: SyncognixCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                          Text(item.$1,
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text(item.$2,
                              style: Theme.of(context).textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Text(item.$3),
                          const SizedBox(height: 14),
                          SyncognixOutlineButton(
                              label: 'Request written scope',
                              fullWidth: true,
                              onPressed: () => context.push('/start',
                                  extra: ScopeSelection(
                                      scopeKeys[item.$1]!, item.$1, item.$2))),
                        ]))),
              const SizedBox(height: 8),
              SyncognixOutlineButton(
                label: 'Not sure? Build a Project Brief',
                fullWidth: true,
                onPressed: () => context.push('/start'),
              ),
            ],
          ),
        ));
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
    const tabs = [
      'GMB Plans',
      'Website Plans',
      'Social Media',
      'Multi-Platform',
      'Bundles'
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Exclusive Offers')),
      body: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const StudioHeader(
              slug: 'studio-stack',
              eyebrow: 'Curated Bundles',
              title: 'Exclusive Offers',
              subtitle:
                  'High-impact packages for local SEO, websites, social channels, and cloud.',
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 52 + MediaQuery.textScalerOf(context).scale(12),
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
                  side: BorderSide(
                      color: _tab == i
                          ? SyncognixColors.brandAccent(context)
                          : SyncognixColors.border(context)),
                  labelStyle: TextStyle(
                    color: _tab == i
                        ? SyncognixColors.onBrand(context)
                        : SyncognixColors.chipText(context),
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
          (
            'GMB Silver',
            'USD \$399 /mo',
            false,
            [
              '1 profile · Guided week-1 setup',
              '2–3 Google Posts/week',
              '25+ trusted directory citations',
              'Monthly geo-grid rank snapshot'
            ]
          ),
          (
            'GMB Gold',
            'USD \$549 /mo',
            true,
            [
              '1 profile · Priority 72h setup',
              '4–5 Google Posts/week + custom graphics',
              'Done-for-you review responses + SMS/QR campaigns',
              'Weekly 25-point geo-grid tracking'
            ]
          ),
          (
            'GMB Diamond',
            'USD \$849 /mo',
            false,
            [
              'Up to 3 profiles · White-glove onboarding',
              'Daily posts + 75+ premium citations',
              'GEO/AEO & 24/7 AI voice assistant',
              'Daily 49-point geo-grid + live dashboard'
            ]
          ),
        ],
      1 => [
          (
            'Launchpad',
            'USD \$949 one-time',
            false,
            [
              '1-page high-converting site',
              'Custom design + copywriting',
              'GA4 + Meta Pixel + 90+ PageSpeed',
              'Free 1-year hosting + SSL · Launch in 7–10 days'
            ]
          ),
          (
            'Authority',
            'USD \$1,939 one-time',
            true,
            [
              '5–8 custom pages + CMS & blog',
              'Full on-page SEO + keyword mapping',
              'Booking calendar + WhatsApp/chat',
              'Free 1-year hosting & maintenance · 3–4 weeks'
            ]
          ),
          (
            'AI Growth Engine',
            'USD \$3,995 one-time',
            false,
            [
              'Up to 15 pages + AI chatbot & lead qualifier',
              'Voice search & AEO optimization',
              'CRM integration + missed-lead recovery',
              '90-day optimization program · 5–6 weeks'
            ]
          ),
        ],
      2 => [
          (
            'Presence',
            'USD \$650 /mo',
            false,
            [
              '2 platforms · 12 posts/month',
              'Content strategy & monthly calendar',
              'Business-hours comment & DM management'
            ]
          ),
          (
            'Engage',
            'USD \$1,250 /mo',
            true,
            [
              '3 platforms · 20 posts/month + Reels',
              'Stories & engagement campaigns',
              'Quarterly strategy refresh'
            ]
          ),
          (
            'Brand Channel',
            'USD \$2,450 /mo',
            false,
            [
              '4 platforms · 30+ posts/month',
              'Custom photography direction & influencer coordination',
              'Dedicated social manager'
            ]
          ),
        ],
      3 => [
          (
            'Coordinated',
            'USD \$1,650 /mo',
            false,
            [
              '3 platforms · 40 posts across channels',
              'Unified strategy & centralized community management',
              'Cross-platform campaign coordination & monthly call'
            ]
          ),
          (
            'Omnichannel',
            'USD \$2,950 /mo',
            true,
            [
              '4 platforms · 60+ posts across channels + video editing',
              'Paid amplification management included',
              'Consolidated monthly reporting & quarterly summit'
            ]
          ),
          (
            'Brand Machine',
            'USD \$5,950 /mo',
            false,
            [
              '5+ platforms including YouTube · Full creative production',
              'Influencer program coordination & paid amplification',
              'Dedicated brand team & quarterly strategy review'
            ]
          ),
        ],
      _ => [
          (
            'Launch-Ready Digital Experience',
            'USD \$2,950 one-time',
            false,
            [
              'Positioning & experience strategy',
              'Premium UI/UX & responsive build',
              'Analytics & launch support'
            ]
          ),
          (
            'Brand & Growth Accelerator',
            'USD \$2,450 one-time',
            true,
            [
              'Brand & audience clarity workshop',
              'Campaign-ready creative direction',
              'Content, SEO & paid growth roadmap'
            ]
          ),
          (
            'Secure Cloud Foundation',
            'USD \$3,950 one-time',
            false,
            [
              'Infrastructure & risk assessment',
              'Cloud architecture & migration execution',
              'Security hardening & operations runbook'
            ]
          ),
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
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(item.$1,
                          style: Theme.of(context).textTheme.titleLarge),
                      if (item.$3) const SyncognixBadge(label: 'Most popular'),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(item.$2,
                      style: TextStyle(
                          color: SyncognixColors.brandAccent(context),
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 12),
                  ...item.$4.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        children: [
                          Icon(Icons.check_rounded,
                              size: 16,
                              color: SyncognixColors.brandAccent(context)),
                          const SizedBox(width: 8),
                          Expanded(
                              child: Text(f,
                                  style: TextStyle(
                                      color:
                                          SyncognixColors.textPrimary(context),
                                      fontSize: 13.5))),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SyncognixPrimaryButton(
                    label: playOffers.containsKey(item.$1)
                        ? 'Review ${item.$1}'
                        : 'Request a quote',
                    icon: Icons.shop_rounded,
                    fullWidth: true,
                    onPressed: () => !playOffers.containsKey(item.$1)
                        ? context.push('/start',
                            extra: ScopeSelection(
                                scopeKeys[item.$1]!, item.$1, item.$2))
                        : showGooglePlayCheckoutSheet(
                            context,
                            ref,
                            PlayPurchaseItem(
                              productId: playOffers[item.$1]!,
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
