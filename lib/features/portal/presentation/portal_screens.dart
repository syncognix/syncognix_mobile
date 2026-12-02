import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/theme/theme_provider.dart';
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
        body: ResponsiveContent(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SyncognixBadge(label: 'Syncognix Client Portal'),
              const SizedBox(height: 12),
              Text(
                'One clear view of everything we are building together.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 10),
              Text(
                'Sign in to track live project progress, milestones, tasks, weekly briefings, shared documents, invoices, subscriptions, and support tickets.',
                style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 14.5),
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
        ),
      );
    }

    final projectsAsync = ref.watch(portalProjectsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Client Portal'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            tooltip: 'Notifications',
            onPressed: () => context.push('/portal/notifications'),
          ),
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
      body: ResponsiveContent(
        child: RefreshIndicator(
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
                      icon: Icons.notifications_none_rounded,
                      label: 'Alerts',
                      onTap: () => context.push('/portal/notifications'),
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
                          Text('No active projects yet', style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 16)),
                          const SizedBox(height: 6),
                          Text('Once your project scope is confirmed, your milestones, tasks, and weekly briefings will appear here.', style: TextStyle(color: SyncognixColors.textSecondary(context))),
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
                                        child: Text(p.name, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 16)),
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
                                      backgroundColor: SyncognixColors.surfaceSoftBg(context),
                                      color: SyncognixColors.brandAccent(context),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${p.progress}% complete · Status: ${p.status}${p.leadName != null ? ' · Lead: ${p.leadName}' : ''}',
                                    style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 12.5),
                                  ),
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
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: SyncognixColors.brandAccent(context), size: 22),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(color: SyncognixColors.textPrimary(context), fontSize: 12, fontWeight: FontWeight.w600),
            overflow: TextOverflow.ellipsis,
          ),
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
      body: ResponsiveContent(
        child: ListView(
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
                    Text(project!.name, style: TextStyle(color: SyncognixColors.textPrimary(context), fontSize: 20, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: (project!.progress.clamp(0, 100)) / 100,
                      backgroundColor: SyncognixColors.surfaceSoftBg(context),
                      color: SyncognixColors.brandAccent(context),
                    ),
                    const SizedBox(height: 8),
                    Text('${project!.progress}% complete', style: TextStyle(color: SyncognixColors.accentLabel(context), fontWeight: FontWeight.w600)),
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
                  return SyncognixCard(child: Text('No milestones published yet.', style: TextStyle(color: SyncognixColors.textSecondary(context))));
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
                                    color: SyncognixColors.brandAccent(context),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(child: Text(m.title, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w600))),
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
            const SectionHeader(eyebrow: 'Tasks', title: 'Active Tasks & Updates'),
            const SizedBox(height: 10),
            FutureBuilder<List<PortalTask>>(
              future: repo.fetchTasks(projectId),
              builder: (_, snap) {
                final list = snap.data ?? [];
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (list.isEmpty) {
                  return SyncognixCard(child: Text('No active tasks listed yet.', style: TextStyle(color: SyncognixColors.textSecondary(context))));
                }
                return Column(
                  children: list
                      .map((t) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: SyncognixCard(
                              child: Row(
                                children: [
                                  Icon(
                                    t.status == 'done' ? Icons.task_alt_rounded : Icons.pending_actions_rounded,
                                    color: SyncognixColors.brandAccent(context),
                                    size: 20,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(t.title, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w600)),
                                        if (t.assignee != null)
                                          Text('Owner: ${t.assignee}', style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  SyncognixBadge(label: t.status),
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
                  return SyncognixCard(child: Text('No weekly briefings yet.', style: TextStyle(color: SyncognixColors.textSecondary(context))));
                }
                return Column(
                  children: list
                      .map((b) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: SyncognixCard(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(b.title, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700)),
                                  const SizedBox(height: 6),
                                  Text(b.summary, style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5)),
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
    final result = await FilePicker.platform.pickFiles(withData: true);
    if (result == null || result.files.isEmpty) return;
    final picked = result.files.single;
    final bytes = picked.bytes;
    if (bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not read file bytes.')),
        );
      }
      return;
    }
    setState(() => _uploading = true);
    try {
      await ref.read(portalRepositoryProvider).uploadDocumentBytes(bytes, picked.name);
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

  Future<void> _downloadDocument(PortalDocument doc) async {
    try {
      final url = await ref.read(portalRepositoryProvider).getDocumentDownloadUrl(doc.storagePath);
      await AppServices.instance.openExternalUrl(url);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Download failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final docsAsync = ref.watch(portalDocumentsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Documents')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: SyncognixColors.brandAccent(context),
        foregroundColor: SyncognixColors.onBrand(context),
        onPressed: _uploading ? null : _pickAndUpload,
        icon: const Icon(Icons.upload_file_rounded),
        label: Text(_uploading ? 'Uploading...' : 'Upload File'),
      ),
      body: ResponsiveContent(
        child: docsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (docs) => docs.isEmpty
              ? Center(child: Text('No documents shared yet.', style: TextStyle(color: SyncognixColors.textSecondary(context))))
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: docs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final d = docs[i];
                    return SyncognixCard(
                      onTap: () => _downloadDocument(d),
                      child: Row(
                        children: [
                          Icon(Icons.description_outlined, color: SyncognixColors.brandAccent(context)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(d.name, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w600)),
                                if (d.category != null)
                                  Text(d.category!, style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 12)),
                              ],
                            ),
                          ),
                          Icon(Icons.download_rounded, color: SyncognixColors.accentLabel(context), size: 20),
                        ],
                      ),
                    );
                  },
                ),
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
    final subsAsync = ref.watch(portalSubscriptionsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Billing & Invoices')),
      body: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            SyncognixCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Subscriptions & Payment Methods', style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 16)),
                  const SizedBox(height: 6),
                  Text('Manage active renewals and payment cards securely via Whop.', style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5)),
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
            const SectionHeader(eyebrow: 'Engagement plans', title: 'Active Subscriptions'),
            const SizedBox(height: 10),
            subsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
              data: (subs) => subs.isEmpty
                  ? SyncognixCard(child: Text('No active recurring subscriptions on this account.', style: TextStyle(color: SyncognixColors.textSecondary(context))))
                  : Column(
                      children: subs
                          .map((s) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: SyncognixCard(
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(s.planName, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700)),
                                            Text('\$${s.amountUsd.toStringAsFixed(0)}/${s.interval}', style: TextStyle(color: SyncognixColors.brandAccent(context), fontWeight: FontWeight.w700)),
                                          ],
                                        ),
                                      ),
                                      SyncognixBadge(label: s.status.toUpperCase()),
                                    ],
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
            ),
            const SizedBox(height: 22),
            const SectionHeader(eyebrow: 'Invoices', title: 'Invoice History'),
            const SizedBox(height: 12),
            invoicesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Text('Error: $e'),
              data: (invoices) => invoices.isEmpty
                  ? SyncognixCard(child: Text('No invoices found on this account.', style: TextStyle(color: SyncognixColors.textSecondary(context))))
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
                                            Text('Invoice #${inv.invoiceNumber}', style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700)),
                                            Text('\$${inv.amountUsd.toStringAsFixed(2)} USD', style: TextStyle(color: SyncognixColors.brandAccent(context), fontWeight: FontWeight.w700)),
                                          ],
                                        ),
                                      ),
                                      if (inv.status != 'paid' && inv.paymentUrl != null && inv.paymentUrl!.isNotEmpty)
                                        TextButton(
                                          onPressed: () => AppServices.instance.openExternalUrl(inv.paymentUrl!),
                                          child: Text('Pay now', style: TextStyle(color: SyncognixColors.brandAccent(context), fontWeight: FontWeight.w700)),
                                        )
                                      else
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
      ),
    );
  }
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifAsync = ref.watch(portalNotificationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ResponsiveContent(
        child: notifAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Error: $e')),
          data: (list) => list.isEmpty
              ? Center(child: Text('You are all caught up — no new notifications.', style: TextStyle(color: SyncognixColors.textSecondary(context))))
              : ListView.separated(
                  padding: const EdgeInsets.all(20),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, i) {
                    final n = list[i];
                    return SyncognixCard(
                      highlighted: !n.read,
                      onTap: () async {
                        if (!n.read) {
                          await ref.read(portalRepositoryProvider).markNotificationRead(n.id);
                          ref.invalidate(portalNotificationsProvider);
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text(n.title, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700))),
                              SyncognixBadge(label: n.category),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(n.body, style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5)),
                        ],
                      ),
                    );
                  },
                ),
        ),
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
      body: ResponsiveContent(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            const SyncognixBadge(label: '24/7 Human support'),
            const SizedBox(height: 12),
            Text(
              auth.isAuthenticated ? 'Support Tickets' : 'Client Support Center',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 24),
            ),
            const SizedBox(height: 8),
            Text(
              'Get help signing in, finding invoices, managing renewals, and tracking projects.',
              style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 14),
            ),
            const SizedBox(height: 18),
            if (auth.isAuthenticated) ...[
              SyncognixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Open a Support Ticket', style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 16)),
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
                                          Expanded(child: Text(t.subject, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700))),
                                          SyncognixBadge(label: t.status),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(t.message, style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13)),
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
              child: Row(
                children: [
                  Icon(Icons.email_outlined, color: SyncognixColors.brandAccent(context)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Direct Support Email', style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w600)),
                        Text(AppConfig.supportEmail, style: TextStyle(color: SyncognixColors.accentLabel(context), fontSize: 13)),
                      ],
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

class AccountTabScreen extends ConsumerWidget {
  const AccountTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account & Settings'),
        actions: const [ThemeToggleButton()],
      ),
      body: ResponsiveContent(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            SyncognixCard(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                activeThumbColor: SyncognixColors.brandAccent(context),
                secondary: Icon(
                  isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  color: SyncognixColors.brandAccent(context),
                ),
                title: Text(
                  isDark ? 'Dark Theme' : 'Light Theme',
                  style: TextStyle(
                    color: SyncognixColors.textPrimary(context),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  'Toggle between dark and light appearance',
                  style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 12.5),
                ),
                value: isDark,
                onChanged: (_) => ref.read(themeModeProvider.notifier).toggle(),
              ),
            ),
            const SizedBox(height: 14),
            SyncognixCard(
              highlighted: auth.isAuthenticated,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: SyncognixColors.accentSoftBg(context),
                    child: Icon(Icons.person_outline_rounded, color: SyncognixColors.brandAccent(context), size: 28),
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
                          style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w700, fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          auth.isAuthenticated
                              ? 'Syncognix Client Portal'
                              : 'Sign in to access your projects & invoices',
                          style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 12.5),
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
              _SettingsLink('Edit Profile', Icons.badge_outlined, () => _showProfileDialog(context, ref)),
              _SettingsLink('Notifications', Icons.notifications_outlined, () => context.push('/portal/notifications')),
              if (!kIsWeb) ...[
                SyncognixCard(
                  padding: EdgeInsets.zero,
                  child: SwitchListTile(
                    activeThumbColor: SyncognixColors.brandAccent(context),
                    title: Text('Biometric Login Lock', style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w600)),
                    subtitle: Text('Use Face ID / Fingerprint to unlock portal', style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 12.5)),
                    value: auth.biometricEnabled,
                    onChanged: (v) => ref.read(authProvider.notifier).setBiometricEnabled(v),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              SyncognixOutlineButton(
                label: 'Sign out',
                icon: Icons.logout_rounded,
                fullWidth: true,
                onPressed: () => ref.read(authProvider.notifier).signOut(),
              ),
            ],
            const SizedBox(height: 22),
            Text('COMPANY & LEGAL', style: TextStyle(color: SyncognixColors.brandAccent(context), fontSize: 11.5, fontWeight: FontWeight.w700, letterSpacing: 1.1)),
            const SizedBox(height: 10),
            _SettingsLink('About Syncognix', Icons.groups_outlined, () => context.push('/about')),
            _SettingsLink('How We Work', Icons.route_outlined, () => context.push('/how-we-work')),
            _SettingsLink('Business Solutions', Icons.lightbulb_outline, () => context.push('/solutions')),
            _SettingsLink('Engagement Plans', Icons.layers_outlined, () => context.push('/plans')),
            _SettingsLink('Exclusive Offers', Icons.local_offer_outlined, () => context.push('/exclusive-offers')),
            _SettingsLink('Privacy Policy', Icons.privacy_tip_outlined, () => context.push('/legal/privacy')),
            _SettingsLink('Terms of Service', Icons.gavel_outlined, () => context.push('/legal/terms')),
            _SettingsLink('Return Policy', Icons.assignment_return_outlined, () => context.push('/legal/refunds')),
            _SettingsLink('Service Delivery Policy', Icons.verified_outlined, () => context.push('/legal/delivery')),
          ],
        ),
      ),
    );
  }

  void _showProfileDialog(BuildContext context, WidgetRef ref) {
    final userMeta = ref.read(authProvider).user?.userMetadata ?? {};
    final firstCtrl = TextEditingController(text: userMeta['first_name']?.toString() ?? '');
    final lastCtrl = TextEditingController(text: userMeta['last_name']?.toString() ?? '');
    final compCtrl = TextEditingController(text: userMeta['company_name']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SyncognixColors.cardBg(ctx),
        title: Text('Update Profile', style: TextStyle(color: SyncognixColors.textPrimary(ctx))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: firstCtrl, decoration: const InputDecoration(labelText: 'First name')),
            const SizedBox(height: 10),
            TextField(controller: lastCtrl, decoration: const InputDecoration(labelText: 'Last name')),
            const SizedBox(height: 10),
            TextField(controller: compCtrl, decoration: const InputDecoration(labelText: 'Company')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              try {
                await ref.read(portalRepositoryProvider).updateUserProfile(
                      firstName: firstCtrl.text,
                      lastName: lastCtrl.text,
                      companyName: compCtrl.text,
                    );
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated.')));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                }
              }
            },
            child: Text('Save', style: TextStyle(color: SyncognixColors.brandAccent(ctx), fontWeight: FontWeight.w700)),
          ),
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
            Icon(icon, color: SyncognixColors.brandAccent(context), size: 20),
            const SizedBox(width: 12),
            Expanded(child: Text(title, style: TextStyle(color: SyncognixColors.textPrimary(context), fontWeight: FontWeight.w500))),
            Icon(Icons.chevron_right_rounded, color: SyncognixColors.textSecondary(context), size: 18),
          ],
        ),
      ),
    );
  }
}
