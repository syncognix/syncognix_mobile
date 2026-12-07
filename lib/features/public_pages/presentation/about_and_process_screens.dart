import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';

/// Shared photographic hero header that brings visual life to editorial & info screens.
class _VisualPageBanner extends StatelessWidget {
  final String imageAsset;
  final String eyebrow;
  final String title;
  final String subtitle;

  const _VisualPageBanner({
    required this.imageAsset,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: 204,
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
                    const Color(0xFF060E0B).withValues(alpha: 0.28),
                    const Color(0xFF060E0B).withValues(alpha: 0.92),
                  ],
                ),
              ),
            ),
            const Positioned(
              top: 14,
              right: 14,
              child: SyncognixMark(
                size: 34,
                showContainer: true,
                forceWhite: true,
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: SyncognixColors.primaryGreen.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: SyncognixColors.mint.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      eyebrow.toUpperCase(),
                      style: const TextStyle(
                        color: SyncognixColors.mint,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      height: 1.15,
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
                      height: 1.35,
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

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const principles = [
      (
        Icons.description_outlined,
        'Scope before sales',
        'Deliverables, owners, timing, and pricing are written down before production begins.',
      ),
      (
        Icons.engineering_outlined,
        'Specialists stay involved',
        'The senior leads making architectural decisions remain hands-on through delivery.',
      ),
      (
        Icons.visibility_outlined,
        'Progress stays visible',
        'Milestones, live demos, and weekly briefings stay transparent inside your Client Portal.',
      ),
      (
        Icons.support_agent_outlined,
        'Support has a route',
        'You always know where to ask, who owns the answer, and what happens after launch.',
      ),
    ];

    const standards = [
      (
        Icons.verified_outlined,
        'Say what is true',
        'Direct guidance on cost, technical risk, tradeoffs, and realistic launch windows.',
      ),
      (
        Icons.preview_outlined,
        'Show the work',
        'Frequent milestone reviews make changes easy to inspect and approve early.',
      ),
      (
        Icons.key_outlined,
        'Own the handoff',
        'Full credentials, repositories, design systems, and runbooks belong to you.',
      ),
      (
        Icons.shield_outlined,
        'Protect the basics',
        'Security, accessibility, speed, backups, and maintainability built in by default.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('About Syncognix')),
      body: ResponsiveContent(
        maxWidth: 820,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          children: [
            const _VisualPageBanner(
              imageAsset: 'assets/images/sections/about_connected-team.webp',
              eyebrow: 'Global Studio',
              title: 'Zero handoffs. Zero guesswork.',
              subtitle:
                  'Product strategy, design, engineering, cloud, AI, and growth under one written scope.',
            ),
            const SizedBox(height: 16),

            // Quick visual proof pills
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                SyncognixBadge(
                  label: 'Remote-First',
                  icon: Icons.public_rounded,
                ),
                SyncognixBadge(
                  label: '70+ Countries',
                  icon: Icons.groups_outlined,
                ),
                SyncognixBadge(
                  label: 'Written Scope',
                  icon: Icons.task_alt_rounded,
                ),
              ],
            ),
            const SizedBox(height: 22),

            const SectionHeader(eyebrow: 'Operating Model', title: 'How we operate'),
            const SizedBox(height: 12),
            ...principles.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SyncognixCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: SyncognixColors.accentSoftBg(context),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          p.$1,
                          size: 20,
                          color: SyncognixColors.brandAccent(context),
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              p.$2,
                              style: TextStyle(
                                color: SyncognixColors.textPrimary(context),
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              p.$3,
                              style: TextStyle(
                                color: SyncognixColors.textSecondary(context),
                                fontSize: 13.5,
                                height: 1.45,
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

            const SizedBox(height: 16),
            // Expandable Standards Deck (keeps page crisp & scannable)
            SyncognixCard(
              padding: EdgeInsets.zero,
              child: ExpansionTile(
                initiallyExpanded: true,
                iconColor: SyncognixColors.brandAccent(context),
                collapsedIconColor: SyncognixColors.textSecondary(context),
                title: Text(
                  'Working standards you can inspect',
                  style: TextStyle(
                    color: SyncognixColors.textPrimary(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 15.5,
                  ),
                ),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: standards
                    .map(
                      (s) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              s.$1,
                              size: 18,
                              color: SyncognixColors.brandAccent(context),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.$2,
                                    style: TextStyle(
                                      color: SyncognixColors.textPrimary(context),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    s.$3,
                                    style: TextStyle(
                                      color:
                                          SyncognixColors.textSecondary(context),
                                      fontSize: 13,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                    .toList(),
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
}

class HowWeWorkScreen extends StatelessWidget {
  const HowWeWorkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const phases = [
      (
        '01',
        Icons.edit_note_rounded,
        'Share the project brief',
        'Tell us what needs to change, what you already have, and your target launch date.',
        'Deliverable: Recommended package, fixed quote, or strategy roadmap.',
      ),
      (
        '02',
        Icons.fact_check_outlined,
        'Confirm scope & owners',
        'Approve exact deliverables, assumptions, timeline, pricing, and client inputs.',
        'Deliverable: Written scope with named owners & acceptance criteria.',
      ),
      (
        '03',
        Icons.track_changes_rounded,
        'Review each milestone',
        'Inspect working builds in your Client Portal and share consolidated feedback.',
        'Deliverable: Transparent log of demos, approvals, and weekly briefs.',
      ),
      (
        '04',
        Icons.rocket_launch_outlined,
        'Launch & full ownership',
        'Verify production readiness and take ownership of all repos, files, and credentials.',
        'Deliverable: Live launch, handover docs, and clear support routing.',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('How We Work')),
      body: ResponsiveContent(
        maxWidth: 820,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          children: [
            const _VisualPageBanner(
              imageAsset:
                  'assets/images/sections/home_process-visible-progress.webp',
              eyebrow: '4-Step Delivery',
              title: 'From brief to handover.',
              subtitle:
                  'A transparent engineering rhythm built for clarity at every milestone.',
            ),
            const SizedBox(height: 20),

            // Connected Visual Timeline
            ...List.generate(phases.length, (i) {
              final p = phases[i];
              final isLast = i == phases.length - 1;
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Step node + vertical connector
                    SizedBox(
                      width: 38,
                      child: Column(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: const BoxDecoration(
                              gradient: SyncognixColors.brandGradient,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: Text(
                                p.$1,
                                style: const TextStyle(
                                  color: SyncognixColors.background,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                          if (!isLast)
                            Expanded(
                              child: Container(
                                width: 2,
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                color: SyncognixColors.brandAccent(context)
                                    .withValues(alpha: 0.30),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                        child: SyncognixCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    p.$2,
                                    size: 18,
                                    color: SyncognixColors.brandAccent(context),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      p.$3,
                                      style: TextStyle(
                                        color: SyncognixColors.textPrimary(
                                            context),
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 7),
                              Text(
                                p.$4,
                                style: TextStyle(
                                  color: SyncognixColors.textSecondary(context),
                                  fontSize: 13.5,
                                  height: 1.45,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: SyncognixColors.accentSoftBg(context),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  p.$5,
                                  style: TextStyle(
                                    color: SyncognixColors.accentLabel(context),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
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
            }),

            const SizedBox(height: 18),
            SyncognixCard(
              highlighted: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        color: SyncognixColors.brandAccent(context),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Need clarity first? \$150 Strategy Session',
                          style: TextStyle(
                            color: SyncognixColors.textPrimary(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 15.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Includes a written technical & scope action plan—100% credited toward any package started within 30 days.',
                    style: TextStyle(
                      color: SyncognixColors.textSecondary(context),
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 14),
                  SyncognixPrimaryButton(
                    label: 'Start a Project Brief',
                    icon: Icons.arrow_forward_rounded,
                    fullWidth: true,
                    onPressed: () => context.push('/start'),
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

class SolutionsScreen extends StatelessWidget {
  const SolutionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const solutions = [
      (
        Icons.language_rounded,
        'Launch or rebuild a website',
        'High-converting buyer pages, clean URL redirects, and fast mobile performance.',
        'KPI: Conversion speed & PageSpeed 90+',
        '/services/web-app-development/business-website',
        'Business Website Design',
      ),
      (
        Icons.developer_board_rounded,
        'Build a product or internal tool',
        'Focused first release with clean roles, APIs, and verifiable acceptance checks.',
        'KPI: Task completion & release readiness',
        '/services/software-engineering/custom-software',
        'Custom Software',
      ),
      (
        Icons.hub_outlined,
        'Connect CRM & automate handoffs',
        'Eliminate manual intake with automated routing, alerts, and AI triage.',
        'KPI: Intake-to-owner response time',
        '/services/ai-automation/workflow-automation',
        'Workflow Automation',
      ),
      (
        Icons.trending_up_rounded,
        'Attract qualified demand',
        'Fix funnel drop-offs and measure every enquiry back to its true growth channel.',
        'KPI: Qualified pipeline & CAC clarity',
        '/services/digital-marketing/seo-management',
        'SEO & Growth',
      ),
      (
        Icons.cloud_done_outlined,
        'Modernize cloud infrastructure',
        'Migrate workloads cleanly with observability, rollback safety, and cost control.',
        'KPI: Uptime SLA & cloud spend efficiency',
        '/services/cloud-devops',
        'Cloud & DevOps',
      ),
      (
        Icons.support_outlined,
        'Keep day-to-day IT reliable',
        'Structured escalation ownership, proactive monitoring, and clear response windows.',
        'KPI: Mean time to resolution',
        '/services/managed-it',
        'Managed IT',
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Business Solutions')),
      body: ResponsiveContent(
        maxWidth: 820,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
          children: [
            const _VisualPageBanner(
              imageAsset: 'assets/images/v15/global_network.jpg',
              eyebrow: 'Outcome-First',
              title: 'What do you want to achieve?',
              subtitle:
                  'Jump directly from business outcome to the right Syncognix discipline.',
            ),
            const SizedBox(height: 18),
            ...solutions.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SyncognixCard(
                  onTap: () => context.push(s.$5),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: SyncognixColors.accentSoftBg(context),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              s.$1,
                              size: 20,
                              color: SyncognixColors.brandAccent(context),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              s.$2,
                              style: TextStyle(
                                color: SyncognixColors.textPrimary(context),
                                fontWeight: FontWeight.w700,
                                fontSize: 15.5,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 14,
                            color: SyncognixColors.brandAccent(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        s.$3,
                        style: TextStyle(
                          color: SyncognixColors.textSecondary(context),
                          fontSize: 13.5,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          SyncognixBadge(label: s.$4, icon: Icons.speed_rounded),
                          Text(
                            'Explore ${s.$6} →',
                            style: TextStyle(
                              color: SyncognixColors.brandAccent(context),
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LegalScreen extends StatelessWidget {
  final String docType;
  const LegalScreen({super.key, required this.docType});

  @override
  Widget build(BuildContext context) {
    final (title, subtitle, highlights, externalUrl) = switch (docType) {
      'privacy' => (
          'Privacy Policy',
          'How Syncognix protects, encrypts, and lets you control your data.',
          const [
            (
              Icons.person_outline_rounded,
              'Minimal Data Collected',
              'Only information needed to scope, deliver, and support your project: name, email, optional phone/company, project briefs, portal files, and support messages.',
            ),
            (
              Icons.lock_outline_rounded,
              'Encryption & Row-Level Access',
              'All network traffic uses HTTPS/TLS. Client Portal records are isolated per workspace via strict server-side authentication and access controls.',
            ),
            (
              Icons.shop_rounded,
              'Google Play Billing Security',
              'In-app purchases and subscriptions are processed by Google Play Billing. Syncognix never collects or stores payment card numbers.',
            ),
            (
              Icons.delete_outline_rounded,
              'Instant Account Deletion',
              'Delete your Client Portal account and personal data anytime via Account & Settings → Delete Account & Data, or email ${AppConfig.supportEmail}.',
            ),
          ],
          AppConfig.privacyPolicyUrl,
        ),
      'terms' => (
          'Terms of Service',
          'Clear written agreements governing every Syncognix engagement.',
          const [
            (
              Icons.description_outlined,
              'Written Scope First',
              'Every engagement starts with a written scope detailing deliverables, milestones, exclusions, and fixed USD pricing before production begins.',
            ),
            (
              Icons.copyright_rounded,
              'Client IP Ownership',
              'Upon full payment, you own all delivered source code, design files, and configured accounts unless third-party licenses apply.',
            ),
          ],
          AppConfig.termsOfServiceUrl,
        ),
      'refunds' => (
          'Refunds & Cancellations',
          'Transparent cancellation and consultation credit terms.',
          const [
            (
              Icons.autorenew_rounded,
              'Cancel Retainers Anytime',
              'Manage or cancel recurring plans before your next renewal date directly inside Google Play Subscriptions or your Client Portal.',
            ),
            (
              Icons.redeem_outlined,
              'Consultation Credit',
              'The USD \$150 strategy session fee is 100% credited toward any package started within 30 days.',
            ),
            (
              Icons.verified_user_outlined,
              'Google Play Protection',
              'Refund eligibility follows Google Play Billing policies and the milestone acceptance terms in your written scope.',
            ),
          ],
          AppConfig.termsOfServiceUrl,
        ),
      'eula' => (
          'End User License Agreement',
          'Licensing for proprietary Syncognix templates and software components.',
          const [
            (
              Icons.code_rounded,
              'Proprietary Components',
              'Applies to proprietary tools, templates, and licensed modules supplied by Syncognix as part of a client engagement.',
            ),
          ],
          AppConfig.termsOfServiceUrl,
        ),
      _ => (
          'Service Delivery Policy',
          'How we scope, track, launch, and hand over every engagement.',
          const [
            (
              Icons.assignment_turned_in_outlined,
              'Named Owners & Milestones',
              'Every project begins with a written scope, named delivery owners, and clear milestone reviews inside the Client Portal.',
            ),
            (
              Icons.handshake_outlined,
              'Formal Handover & Support',
              'Completed engagements include full credential transfer, documentation, and clear post-launch support routing.',
            ),
          ],
          AppConfig.siteBaseUrl,
        ),
    };

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ResponsiveContent(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 36),
          children: [
            const SyncognixBadge(
              label: 'Legal & Trust',
              icon: Icons.gavel_rounded,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontSize: 25),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                color: SyncognixColors.textSecondary(context),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 18),
            ...highlights.map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SyncognixCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: SyncognixColors.accentSoftBg(context),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          h.$1,
                          size: 19,
                          color: SyncognixColors.brandAccent(context),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              h.$2,
                              style: TextStyle(
                                color: SyncognixColors.textPrimary(context),
                                fontWeight: FontWeight.w700,
                                fontSize: 14.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              h.$3,
                              style: TextStyle(
                                color: SyncognixColors.textSecondary(context),
                                fontSize: 13.5,
                                height: 1.5,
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
            const SizedBox(height: 12),
            SyncognixOutlineButton(
              label: 'View full policy on syncognix.com',
              icon: Icons.open_in_new_rounded,
              fullWidth: true,
              onPressed: () => AppServices.instance.openExternalUrl(externalUrl),
            ),
          ],
        ),
      ),
    );
  }
}
