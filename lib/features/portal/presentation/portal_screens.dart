import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../data/portal_repository.dart';

class ProjectsTabScreen extends ConsumerWidget {
  const ProjectsTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Projects & Portal')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SyncognixBadge(label: 'Syncognix Client Portal'),
            const SizedBox(height: 12),
            Text(
              'One clear view of everything we are building together.',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 10),
            const Text(
              'Sign in to track live project progress, milestones, tasks, weekly briefings, shared documents, invoices, and support tickets.',
              style: TextStyle(color: SyncognixColors.muted, fontSize: 14.5),
            ),
            if (!AppConfig.isSupabaseConfigured) ...[
              const SizedBox(height: 14),
              const BackendConfigBanner(featureName: 'Client Portal'),
            ],
            const SizedBox(height: 20),
            SyncognixPrimaryButton(
              label: 'Sign in to Client Portal',
              icon: Icons.login_rounded,
              fullWidth: true,
              onPressed: () => context.push('/auth/login'),
            ),
            const SizedBox(height: 12),
            SyncognixOutlineButton(
              label: 'New project? Start a Project Brief',
              icon: Icons.rocket_launch_outlined,
              fullWidth: true,
              onPressed: () => context.push('/start'),
            ),
          ],
        ),
      );
    }

    final projectsAsync = ref.watch(portalProjectsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Client Portal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_outlined),
            tooltip: 'Documents',
            onPressed: () => context.push('/portal/documents'),
          ),
          IconButton(
            icon: const Icon(Icons.receipt_long_outlined),
            tooltip: 'Billing & Invoices',
            onPressed: () => context.push('/portal/billing'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(portalProjectsProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            Row(
              children: [
                Expanded(
                  child: _QuickPortalTile(
                    icon: Icons.folder_copy_outlined,
                    label: 'Documents',
                    onTap: () => context.push('/portal/documents'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickPortalTile(
                    icon: Icons.receipt_long_outlined,
                    label: 'Billing',
                    onTap: () => context.push('/portal/billing'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _QuickPortalTile(
                    icon: Icons.support_agent_outlined,
                    label: 'Tickets',
                    onTap: () => context.go('/support'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const SectionHeader(eyebrow: 'Active work', title: 'Your Projects'),
            const SizedBox(height: 12),
            projectsAsync.when(
              loading: () => const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator())),
              error: (e, _) => SyncognixCard(child: Text('Could not load projects: $e')),
              data: (projects) {
                if (projects.isEmpty) {
                  return SyncognixCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('No active projects yet', style: TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                        const SizedBox(height: 6),
                        const Text('Once your project scope is confirmed, your milestones, tasks, and weekly briefings will appear here.', style: TextStyle(color: SyncognixColors.muted)),
                        const SizedBox(height: 14),
                        SyncognixPrimaryButton(
                          label: 'Start a Project Brief',
                          fullWidth: true,
                          onPressed: () => context.push('/start'),
                        ),
                      ],
                    ),
                  );
                }
                return Column(
                  children: projects
                      .map(
                        (p) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: SyncognixCard(
                            onTap: () => context.push('/portal/projects/${p.id}', extra: p),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(p.name, style: const TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                                    ),
                                    SyncognixBadge(label: p.phase),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(999),
                                  child: LinearProgressIndicator(
                                    value: (p.progress.clamp(0, 100)) / 100,
                                    minHeight: 6,
                                    backgroundColor: SyncognixColors.surfaceSoft,
                                    color: SyncognixColors.primaryGreen,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('${p.progress}% complete · Status: ${p.status}', style: const TextStyle(color: SyncognixColors.muted, fontSize: 12.5)),
                              ],
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickPortalTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickPortalTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SyncognixCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: SyncognixColors.primaryGreen, size: 22),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: SyncognixColors.white, fontSize: 12.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class ProjectDetailScreen extends ConsumerWidget {
  final String projectId;
  final PortalProject? project;
  const ProjectDetailScreen({super.key, required this.projectId, this.project});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.read(portalRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: Text(project?.name ?? 'Project Details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (project != null)
            SyncognixCard(
              highlighted: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SyncognixBadge(label: project!.phase),
                  const SizedBox(height: 10),
                  Text(project!.name, style: const TextStyle(color: SyncognixColors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: (project!.progress.clamp(0, 100)) / 100,
                    backgroundColor: SyncognixColors.surfaceSoft,
                    color: SyncognixColors.primaryGreen,
                  ),
                  const SizedBox(height: 8),
                  Text('${project!.progress}% complete', style: const TextStyle(color: SyncognixColors.accentText, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          const SizedBox(height: 22),
          const SectionHeader(eyebrow: 'Milestones', title: 'Delivery Milestones'),
          const SizedBox(height: 10),
          FutureBuilder<List<PortalMilestone>>(
            future: repo.fetchMilestones(projectId),
            builder: (_, snap) {
              final list = snap.data ?? [];
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (list.isEmpty) {
                return const SyncognixCard(child: Text('No milestones published yet.', style: TextStyle(color: SyncognixColors.muted)));
              }
              return Column(
                children: list
                    .map((m) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SyncognixCard(
                            child: Row(
                              children: [
                                Icon(
                                  m.status == 'completed' ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
                                  color: SyncognixColors.primaryGreen,
                                ),
                                const SizedBox(width: 12),
                                Expanded(child: Text(m.title, style: const TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w600))),
                                SyncognixBadge(label: m.status),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              );
            },
          ),
          const SizedBox(height: 22),
          const SectionHeader(eyebrow: 'Weekly briefings', title: 'Progress Briefings'),
          const SizedBox(height: 10),
          FutureBuilder<List<PortalBriefing>>(
            future: repo.fetchBriefings(projectId),
            builder: (_, snap) {
              final list = snap.data ?? [];
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (list.isEmpty) {
                return const SyncognixCard(child: Text('No weekly briefings yet.', style: TextStyle(color: SyncognixColors.muted)));
              }
              return Column(
                children: list
                    .map((b) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: SyncognixCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(b.title, style: const TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Text(b.summary, style: const TextStyle(color: SyncognixColors.muted, fontSize: 13.5)),
                              ],
                            ),
                          ),
                        ))
                    .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  bool _uploading = false;

  Future<void> _pickAndUpload() async {
    final result = await FilePicker.platform.pickFiles();
    if (result == null || result.files.single.path == null) return;
    setState(() => _uploading = true);
    try {
      final f = File(result.files.single.path!);
      await ref.read(portalRepositoryProvider).uploadDocument(f, result.files.single.name);
      ref.invalidate(portalDocumentsProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Document uploaded securely.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final docsAsync = ref.watch(portalDocumentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Documents')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: SyncognixColors.primaryGreen,
        foregroundColor: SyncognixColors.background,
        onPressed: _uploading ? null : _pickAndUpload,
        icon: const Icon(Icons.upload_file_rounded),
        label: Text(_uploading ? 'Uploading...' : 'Upload File'),
      ),
      body: docsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (docs) => docs.isEmpty
            ? const Center(child: Text('No documents shared yet.', style: TextStyle(color: SyncognixColors.muted)))
            : ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) {
                  final d = docs[i];
                  return SyncognixCard(
                    child: Row(
                      children: [
                        const Icon(Icons.description_outlined, color: SyncognixColors.primaryGreen),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(d.name, style: const TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w600)),
                              if (d.category != null)
                                Text(d.category!, style: const TextStyle(color: SyncognixColors.muted, fontSize: 12)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}

class BillingScreen extends ConsumerWidget {
  const BillingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoicesAsync = ref.watch(portalInvoicesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Billing & Invoices')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SyncognixCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Subscriptions & Payment Methods', style: TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                const SizedBox(height: 6),
                const Text('Manage active renewals and payment cards securely via Whop.', style: TextStyle(color: SyncognixColors.muted, fontSize: 13.5)),
                const SizedBox(height: 12),
                SyncognixOutlineButton(
                  label: 'Manage Billing on Whop',
                  icon: Icons.open_in_new_rounded,
                  fullWidth: true,
                  onPressed: () => AppServices.instance.openExternalUrl('https://whop.com/hub'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const SectionHeader(eyebrow: 'Invoices', title: 'Invoice History'),
          const SizedBox(height: 12),
          invoicesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error: $e'),
            data: (invoices) => invoices.isEmpty
                ? const SyncognixCard(child: Text('No invoices found on this account.', style: TextStyle(color: SyncognixColors.muted)))
                : Column(
                    children: invoices
                        .map((inv) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: SyncognixCard(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Invoice #${inv.invoiceNumber}', style: const TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w700)),
                                          Text('\$${inv.amountUsd.toStringAsFixed(2)} USD', style: const TextStyle(color: SyncognixColors.primaryGreen, fontWeight: FontWeight.w700)),
                                        ],
                                      ),
                                    ),
                                    SyncognixBadge(label: inv.status.toUpperCase()),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  ),
          ),
        ],
      ),
    );
  }
}

class SupportTabScreen extends ConsumerStatefulWidget {
  const SupportTabScreen({super.key});

  @override
  ConsumerState<SupportTabScreen> createState() => _SupportTabScreenState();
}

class _SupportTabScreenState extends ConsumerState<SupportTabScreen> {
  final _subjectCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();

  @override
  void dispose() {
    _subjectCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Client Support')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SyncognixBadge(label: '24/7 Human support'),
          const SizedBox(height: 12),
          Text(
            auth.isAuthenticated ? 'Support Tickets' : 'Client Support Center',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24),
          ),
          const SizedBox(height: 8),
          const Text(
            'Get help signing in, finding invoices, managing renewals, and tracking projects.',
            style: TextStyle(color: SyncognixColors.muted, fontSize: 14),
          ),
          const SizedBox(height: 18),
          if (auth.isAuthenticated) ...[
            SyncognixCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Open a Support Ticket', style: TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 12),
                  TextField(controller: _subjectCtrl, decoration: const InputDecoration(labelText: 'Subject', hintText: 'Project or invoice reference')),
                  const SizedBox(height: 10),
                  TextField(controller: _msgCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Message', hintText: 'Describe what happened and what you expected')),
                  const SizedBox(height: 14),
                  SyncognixPrimaryButton(
                    label: 'Submit Support Ticket',
                    fullWidth: true,
                    onPressed: () async {
                      if (_subjectCtrl.text.trim().isEmpty || _msgCtrl.text.trim().isEmpty) return;
                      try {
                        await ref.read(portalRepositoryProvider).createTicket(
                              subject: _subjectCtrl.text,
                              message: _msgCtrl.text,
                            );
                        _subjectCtrl.clear();
                        _msgCtrl.clear();
                        ref.invalidate(portalTicketsProvider);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Support ticket submitted.')));
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                        }
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ref.watch(portalTicketsProvider).when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => Text('Error: $e'),
                  data: (tickets) => Column(
                    children: tickets
                        .map((t) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: SyncognixCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(child: Text(t.subject, style: const TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w700))),
                                        SyncognixBadge(label: t.status),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(t.message, style: const TextStyle(color: SyncognixColors.muted, fontSize: 13)),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                ),
          ] else ...[
            SyncognixPrimaryButton(
              label: 'Sign in to Client Portal',
              icon: Icons.login_rounded,
              fullWidth: true,
              onPressed: () => context.push('/auth/login'),
            ),
            const SizedBox(height: 12),
            SyncognixOutlineButton(
              label: 'Contact Syncognix Team',
              icon: Icons.mail_outline_rounded,
              fullWidth: true,
              onPressed: () => context.push('/contact'),
            ),
          ],
          const SizedBox(height: 20),
          SyncognixCard(
            onTap: () => AppServices.instance.openExternalUrl('mailto:${AppConfig.supportEmail}'),
            child: const Row(
              children: [
                Icon(Icons.email_outlined, color: SyncognixColors.primaryGreen),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Direct Support Email', style: TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w600)),
                      Text(AppConfig.supportEmail, style: TextStyle(color: SyncognixColors.accentText, fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AccountTabScreen extends ConsumerWidget {
  const AccountTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Account & Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          SyncognixCard(
            highlighted: auth.isAuthenticated,
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: SyncognixColors.accentSoft,
                  child: Icon(Icons.person_outline_rounded, color: SyncognixColors.primaryGreen, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        auth.isAuthenticated
                            ? (auth.user?.email ?? 'Authenticated Client')
                            : 'Public Visitor',
                        style: const TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w700, fontSize: 16),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        auth.isAuthenticated
                            ? 'Syncognix Client Portal'
                            : 'Sign in to access your projects & invoices',
                        style: const TextStyle(color: SyncognixColors.muted, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (!auth.isAuthenticated) ...[
            SyncognixPrimaryButton(
              label: 'Sign in to Client Portal',
              icon: Icons.login_rounded,
              fullWidth: true,
              onPressed: () => context.push('/auth/login'),
            ),
            const SizedBox(height: 10),
            SyncognixOutlineButton(
              label: 'Create Client Account',
              fullWidth: true,
              onPressed: () => context.push('/auth/sign-up'),
            ),
          ] else ...[
            SyncognixCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                activeThumbColor: SyncognixColors.primaryGreen,
                title: const Text('Biometric Login Lock', style: TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w600)),
                subtitle: const Text('Use Face ID / Fingerprint to unlock portal', style: TextStyle(color: SyncognixColors.muted, fontSize: 12.5)),
                value: auth.biometricEnabled,
                onChanged: (v) => ref.read(authProvider.notifier).setBiometricEnabled(v),
              ),
            ),
            const SizedBox(height: 12),
            SyncognixOutlineButton(
              label: 'Sign out',
              icon: Icons.logout_rounded,
              fullWidth: true,
              onPressed: () => ref.read(authProvider.notifier).signOut(),
            ),
          ],
          const SizedBox(height: 22),
          const Text('COMPANY & LEGAL', style: TextStyle(color: SyncognixColors.primaryGreen, fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
          const SizedBox(height: 10),
          _SettingsLink('About Syncognix', Icons.groups_outlined, () => context.push('/about')),
          _SettingsLink('How We Work', Icons.route_outlined, () => context.push('/how-we-work')),
          _SettingsLink('Engagement Plans', Icons.layers_outlined, () => context.push('/plans')),
          _SettingsLink('Exclusive Offers', Icons.local_offer_outlined, () => context.push('/exclusive-offers')),
          _SettingsLink('Privacy Policy', Icons.privacy_tip_outlined, () => context.push('/legal/privacy')),
          _SettingsLink('Terms of Service', Icons.gavel_outlined, () => context.push('/legal/terms')),
        ],
      ),
    );
  }
}

class _SettingsLink extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const _SettingsLink(this.title, this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SyncognixCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: SyncognixColors.primaryGreen, size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: const TextStyle(color: SyncognixColors.white, fontWeight: FontWeight.w500))),
            const Icon(Icons.chevron_right_rounded, color: SyncognixColors.muted, size: 18),
          ],
        ),
      ),
    );
  }
}
