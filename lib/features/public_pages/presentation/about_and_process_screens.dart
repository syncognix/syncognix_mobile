import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const principles = [
      ('Scope before sales', 'Deliverables, responsibilities, timing, and price are written down before an engagement begins.'),
      ('Specialists stay involved', 'The people making the key decisions remain close enough to explain them and own the result.'),
      ('Progress stays visible', 'Milestones, demos, open questions, and next actions live in a shared working rhythm.'),
      ('Support has a route', 'Clients know where to ask, who owns the response, and what happens after launch.'),
    ];
    const standards = [
      ('Say what is true', 'Recommendations survive direct questions about cost, risk, tradeoffs, and timing.'),
      ('Show the work', 'Frequent reviews make decisions easier to inspect, change, and approve before they become expensive.'),
      ('Own the handoff', 'Documentation, access, training, and post-launch responsibilities are part of delivery.'),
      ('Protect the basics', 'Security, accessibility, performance, backups, and maintainability are operating requirements.'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('About Syncognix')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SyncognixBadge(label: 'Company'),
          const SizedBox(height: 12),
          Text(
            'Built to reduce handoffs, surprises, and guesswork.',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 10),
          Text(
            'Syncognix is a remote-first services company for organizations that need several disciplines to work together—product strategy, design, engineering, infrastructure, growth, and day-to-day operational support under one written scope.',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 14.5, height: 1.55),
          ),
          const SizedBox(height: 22),
          const SectionHeader(eyebrow: 'Who we are', title: 'How we operate'),
          const SizedBox(height: 12),
          ...principles.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SyncognixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.$1, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 15.5)),
                    const SizedBox(height: 6),
                    Text(p.$2, style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(eyebrow: 'Why choose Syncognix', title: 'Working standards you can inspect'),
          const SizedBox(height: 12),
          ...standards.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SyncognixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.$1, style: TextStyle(color: SyncognixColors.brandAccent(context), fontWeight: FontWeight.w700, fontSize: 15)),
                    const SizedBox(height: 5),
                    Text(s.$2, style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SyncognixPrimaryButton(
            label: 'Start a Project Brief',
            icon: Icons.arrow_forward_rounded,
            fullWidth: true,
            onPressed: () => context.push('/start'),
          ),
        ],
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
        'Share the project brief',
        'Tell us what needs to change, who the work is for, what you already have, and when you need a result.',
        'What you get: A recommended package, a scoped quote, or a strategy session.'
      ),
      (
        '02',
        'Confirm scope and responsibilities',
        'Review deliverables, assumptions, timeline, pricing, and what your team needs to provide.',
        'What you get: A written scope with owners, milestones, and acceptance criteria.'
      ),
      (
        '03',
        'Review work at each milestone',
        'Check deliverables against the approved scope and send consolidated feedback in the shared workspace.',
        'What you get: A record of decisions, approvals, and agreed changes.'
      ),
      (
        '04',
        'Launch, transfer ownership, and confirm support',
        'Review final outputs and confirm ownership of credentials, files, documentation, and repositories.',
        'What you get: Accepted deliverables, handover materials, and a clear support contact.'
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('How We Work')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SyncognixBadge(label: 'Project delivery'),
          const SizedBox(height: 12),
          Text(
            'From brief to handover.',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 10),
          Text(
            'See what to prepare for your project brief and what to expect from scope, milestone reviews, launch, and handover.',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 14.5),
          ),
          const SizedBox(height: 20),
          ...phases.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SyncognixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(p.$1, style: TextStyle(color: SyncognixColors.brandAccent(context), fontWeight: FontWeight.w800, fontSize: 18)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(p.$2, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 16)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(p.$3, style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5)),
                    const SizedBox(height: 8),
                    Text(p.$4, style: TextStyle(color: SyncognixColors.accentLabel(context), fontSize: 12.5, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SyncognixCard(
            highlighted: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'When a strategy session helps',
                  style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 16),
                ),
                const SizedBox(height: 6),
                Text(
                  'If the direction is still open, the USD \$150 strategy consultation includes a written action plan and is credited toward any package you start within 30 days.',
                  style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5),
                ),
                const SizedBox(height: 14),
                SyncognixPrimaryButton(
                  label: 'Start a Project Brief',
                  fullWidth: true,
                  onPressed: () => context.push('/start'),
                ),
              ],
            ),
          ),
        ],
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
        'Launch or rebuild a business website',
        'Start with the pages that answer buyers’ questions and the action each page should support.',
        'Measure: Forms reach the right person, redirects preserve URLs, mobile performance.',
        '/services/web-app-development/business-website',
        'Business Website Design'
      ),
      (
        'Build a product or internal tool',
        'Choose one user journey for the first release with clear roles and data exchange.',
        'Measure: User task completion and acceptance checks before release.',
        '/services/software-engineering/custom-software',
        'Custom Software Development'
      ),
      (
        'Connect your CRM and automate handoffs',
        'Map where requests enter, how they reach an owner, and which exceptions need human review.',
        'Measure: Time from intake to assignment and manual steps saved.',
        '/services/ai-automation/workflow-automation',
        'Workflow Automation'
      ),
      (
        'Attract and measure qualified demand',
        'Review how prospects find you, where they drop off, and which enquiries convert to sales.',
        'Measure: Qualified enquiries tracked alongside source or campaign.',
        '/services/digital-marketing/seo-management',
        'SEO Management'
      ),
      (
        'Modernize cloud infrastructure',
        'Inventory workloads, dependencies, and hosting costs with planned cutover and rollback.',
        'Measure: Downtime, recovery goals, monitoring coverage, and ongoing cost.',
        '/services/cloud-devops',
        'Cloud & DevOps Services'
      ),
      (
        'Keep day-to-day IT running',
        'List recurring support requests, critical systems, and escalation ownership.',
        'Measure: Escalation contacts, maintenance ownership, and response windows.',
        '/services/managed-it',
        'Managed IT Services'
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Business Solutions')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SyncognixBadge(label: 'Choose an outcome'),
          const SizedBox(height: 12),
          Text(
            'What do you want to achieve?',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 28),
          ),
          const SizedBox(height: 10),
          Text(
            'Find a starting point for your business goal, from launching a website to automating CRM workflows or modernizing cloud infrastructure.',
            style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 14.5),
          ),
          const SizedBox(height: 20),
          ...solutions.map(
            (s) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SyncognixCard(
                onTap: () => context.push(s.$4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.$1, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 6),
                    Text(s.$2, style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5)),
                    const SizedBox(height: 8),
                    Text(s.$3, style: TextStyle(color: SyncognixColors.accentLabel(context), fontSize: 12.5)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Text(
                          'Explore ${s.$5}',
                          style: TextStyle(color: SyncognixColors.brandAccent(context), fontWeight: FontWeight.w600, fontSize: 13),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 15, color: SyncognixColors.brandAccent(context)),
                      ],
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
}

class LegalScreen extends StatelessWidget {
  final String docType;
  const LegalScreen({super.key, required this.docType});

  @override
  Widget build(BuildContext context) {
    final (title, summary, externalUrl) = switch (docType) {
      'privacy' => (
          'Privacy Policy',
          'Syncognix collects only the information needed to scope, deliver, bill, and support your engagements—including your name, work email, optional phone/company details, project briefs, portal files, and support messages. Data is encrypted in transit over HTTPS and restricted to authorized staff via row-level access controls. In-app purchases and recurring plans are processed securely by Google Play Billing; Syncognix never stores payment card numbers.\n\nYou may request permanent deletion of your Client Portal account and personal data directly from Account & Settings → Delete Account & Data, or by emailing ${AppConfig.supportEmail}.',
          AppConfig.privacyPolicyUrl,
        ),
      'terms' => (
          'Terms of Service',
          'All engagements are governed by a written scope confirming deliverables, milestones, exclusions, and pricing before production begins. Published prices are in USD. Client owns delivered code, design files, and accounts upon full payment unless otherwise licensed.',
          AppConfig.termsOfServiceUrl,
        ),
      'refunds' => (
          'Refunds & Cancellations',
          'Monthly subscriptions can be cancelled or managed anytime before the next billing date through Google Play Subscriptions or the Client Portal. The USD \$150 strategy consultation fee is credited toward any package started within 30 days. Refund eligibility follows Google Play Billing policies and the milestone terms in your written scope.',
          AppConfig.termsOfServiceUrl,
        ),
      'eula' => (
          'End User License Agreement (EULA)',
          'Applies to proprietary tools, templates, and licensed software components provided by Syncognix as part of a client engagement.',
          AppConfig.termsOfServiceUrl,
        ),
      _ => (
          'Service Delivery Policy',
          'Every project begins with a written scope, named owners, and milestone schedule. Working demos and decisions are tracked in the Client Portal, followed by formal handover of credentials, documentation, and post-launch support.',
          AppConfig.siteBaseUrl,
        ),
    };

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ResponsiveContent(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SyncognixBadge(label: 'Legal & Policies'),
            const SizedBox(height: 12),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 14),
            SyncognixCard(
              child: Text(
                summary,
                style: TextStyle(color: SyncognixColors.textPrimary(context), fontSize: 14.5, height: 1.6),
              ),
            ),
            const SizedBox(height: 16),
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
