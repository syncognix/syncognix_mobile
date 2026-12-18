import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';
import '../../../core/services/google_play_billing_service.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../../auth/providers/auth_provider.dart';
import '../../syncpulse/syncpulse_agent.dart';
import '../../../core/widgets/glass_art.dart';
import '../data/portal_repository.dart';

Future<void> _refreshPortal(WidgetRef ref) async {
  try {
    ref.invalidate(portalSnapshotProvider);
    await ref.read(portalSnapshotProvider.future);
  } catch (_) {
    // Each visible section renders the provider's error with a retry button.
  }
}

class ProjectsTabScreen extends ConsumerWidget {
  const ProjectsTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);

    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(
            title: const Text('Projects & Portal',
                overflow: TextOverflow.ellipsis),
            actions: const [SyncPulseFloatingButton()]),
        body: ResponsiveContent(
          maxWidth: 720,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            children: [
              const GlassBanner('studio-stack', height: 165),
              const SizedBox(height: 22),
              Text('Your project workspace',
                  style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              const Text(
                  'Review milestones, open shared files and check invoices in one place.'),
              if (!AppConfig.isBackendConfigured) ...[
                const SizedBox(height: 14),
                const BackendConfigBanner(featureName: 'Client Portal'),
              ],
              const SizedBox(height: 18),
              SyncognixPrimaryButton(
                label: 'Sign in to your portal',
                icon: Icons.login_rounded,
                fullWidth: true,
                onPressed: () => context.push('/auth/login'),
              ),
              const SizedBox(height: 12),
              SyncognixOutlineButton(
                label: 'Start a project',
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
          const SyncPulseFloatingButton(),
          IconButton(
              icon: const Icon(Icons.notifications_outlined),
              tooltip: 'Notifications',
              onPressed: () => context.push('/portal/notifications')),
        ],
      ),
      body: ResponsiveContent(
        child: RefreshIndicator(
          onRefresh: () => _refreshPortal(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              if (auth.user?.role == 'admin')
                Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: FilledButton.icon(
                        onPressed: () => context.push('/portal/admin'),
                        icon: const Icon(Icons.admin_panel_settings_outlined),
                        label: const Text('Admin dashboard'))),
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
              const SectionHeader(
                  eyebrow: 'Active work', title: 'Your Projects'),
              const SizedBox(height: 12),
              projectsAsync.when(
                loading: () => const Center(
                    child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator())),
                error: (e, _) => SyncognixErrorCard(
                  message: AppServices.friendlyErrorMessage(e,
                      fallback: 'Could not load your projects right now.'),
                  onRetry: () => _refreshPortal(ref),
                ),
                data: (projects) {
                  if (projects.isEmpty) {
                    return SyncognixCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('No active projects yet',
                              style: TextStyle(
                                  color: SyncognixColors.textPrimary(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16)),
                          const SizedBox(height: 6),
                          Text(
                              'Once your project scope is confirmed, your milestones, tasks, and weekly briefings will appear here.',
                              style: TextStyle(
                                  color:
                                      SyncognixColors.textSecondary(context))),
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
                              onTap: () => context
                                  .push('/portal/projects/${p.id}', extra: p),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(p.name,
                                            style: TextStyle(
                                                color:
                                                    SyncognixColors.textPrimary(
                                                        context),
                                                fontWeight: FontWeight.w700,
                                                fontSize: 16)),
                                      ),
                                      Flexible(
                                          child:
                                              SyncognixBadge(label: p.phase)),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(999),
                                    child: LinearProgressIndicator(
                                      value: (p.progress.clamp(0, 100)) / 100,
                                      minHeight: 6,
                                      backgroundColor:
                                          SyncognixColors.surfaceSoftBg(
                                              context),
                                      color:
                                          SyncognixColors.brandAccent(context),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${p.progress}% complete · Status: ${p.status}${p.leadName != null ? ' · Lead: ${p.leadName}' : ''}',
                                    style: TextStyle(
                                        color: SyncognixColors.textSecondary(
                                            context),
                                        fontSize: 12.5),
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
  const _QuickPortalTile(
      {required this.icon, required this.label, required this.onTap});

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
            textAlign: TextAlign.center,
            style: TextStyle(
                color: SyncognixColors.textPrimary(context),
                fontSize: 12,
                fontWeight: FontWeight.w600),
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
    final milestonesAsync = ref.watch(portalMilestonesProvider(projectId));
    final tasksAsync = ref.watch(portalTasksProvider(projectId));
    final briefingsAsync = ref.watch(portalBriefingsProvider(projectId));

    return Scaffold(
      appBar: AppBar(title: Text(project?.name ?? 'Project Details')),
      body: ResponsiveContent(
        child: RefreshIndicator(
          onRefresh: () => _refreshPortal(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
            children: [
              if (project != null)
                SyncognixCard(
                  highlighted: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SyncognixBadge(label: project!.phase),
                      const SizedBox(height: 10),
                      Text(project!.name,
                          style: TextStyle(
                              color: SyncognixColors.textPrimary(context),
                              fontSize: 20,
                              fontWeight: FontWeight.w700)),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: (project!.progress.clamp(0, 100)) / 100,
                        backgroundColor: SyncognixColors.surfaceSoftBg(context),
                        color: SyncognixColors.brandAccent(context),
                      ),
                      const SizedBox(height: 8),
                      Text('${project!.progress}% complete',
                          style: TextStyle(
                              color: SyncognixColors.accentLabel(context),
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              const SizedBox(height: 22),
              const SectionHeader(
                  eyebrow: 'Milestones', title: 'Delivery Milestones'),
              const SizedBox(height: 10),
              milestonesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => SyncognixErrorCard(
                  message: AppServices.friendlyErrorMessage(e,
                      fallback: 'Could not load milestones.'),
                  onRetry: () => _refreshPortal(ref),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return SyncognixCard(
                        child: Text('No milestones published yet.',
                            style: TextStyle(
                                color:
                                    SyncognixColors.textSecondary(context))));
                  }
                  return Column(
                    children: list
                        .map((m) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: SyncognixCard(
                                child: Row(
                                  children: [
                                    Icon(
                                      m.status == 'completed'
                                          ? Icons.check_circle_rounded
                                          : Icons.radio_button_unchecked,
                                      color:
                                          SyncognixColors.brandAccent(context),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                        child: Text(m.title,
                                            style: TextStyle(
                                                color:
                                                    SyncognixColors.textPrimary(
                                                        context),
                                                fontWeight: FontWeight.w600))),
                                    Flexible(
                                        child: SyncognixBadge(label: m.status)),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                  eyebrow: 'Tasks', title: 'Active Tasks & Updates'),
              const SizedBox(height: 10),
              tasksAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => SyncognixErrorCard(
                  message: AppServices.friendlyErrorMessage(e,
                      fallback: 'Could not load tasks.'),
                  onRetry: () => _refreshPortal(ref),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return SyncognixCard(
                        child: Text('No active tasks listed yet.',
                            style: TextStyle(
                                color:
                                    SyncognixColors.textSecondary(context))));
                  }
                  return Column(
                    children: list
                        .map((t) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: SyncognixCard(
                                child: Row(
                                  children: [
                                    Icon(
                                      t.status == 'done'
                                          ? Icons.task_alt_rounded
                                          : Icons.pending_actions_rounded,
                                      color:
                                          SyncognixColors.brandAccent(context),
                                      size: 20,
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(t.title,
                                              style: TextStyle(
                                                  color: SyncognixColors
                                                      .textPrimary(context),
                                                  fontWeight: FontWeight.w600)),
                                          if (t.assignee != null)
                                            Text('Owner: ${t.assignee}',
                                                style: TextStyle(
                                                    color: SyncognixColors
                                                        .textSecondary(context),
                                                    fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    Flexible(
                                        child: SyncognixBadge(label: t.status)),
                                  ],
                                ),
                              ),
                            ))
                        .toList(),
                  );
                },
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                  eyebrow: 'Weekly briefings', title: 'Progress Briefings'),
              const SizedBox(height: 10),
              briefingsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => SyncognixErrorCard(
                  message: AppServices.friendlyErrorMessage(e,
                      fallback: 'Could not load weekly briefings.'),
                  onRetry: () => _refreshPortal(ref),
                ),
                data: (list) {
                  if (list.isEmpty) {
                    return SyncognixCard(
                        child: Text('No weekly briefings yet.',
                            style: TextStyle(
                                color:
                                    SyncognixColors.textSecondary(context))));
                  }
                  return Column(
                    children: list
                        .map((b) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: SyncognixCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(b.title,
                                        style: TextStyle(
                                            color: SyncognixColors.textPrimary(
                                                context),
                                            fontWeight: FontWeight.w700)),
                                    const SizedBox(height: 6),
                                    Text(b.summary,
                                        style: TextStyle(
                                            color:
                                                SyncognixColors.textSecondary(
                                                    context),
                                            fontSize: 13.5)),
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
    if (_uploading) return;
    final userId = ref.read(authProvider).user?.id;
    if (userId == null) return;
    FilePickerResult? result;
    try {
      // Use Storage Access Framework streaming on Android/iOS so large files are
      // validated before loading into memory (prevents OOM on limited-RAM Android 10 devices).
      result = await FilePicker.platform.pickFiles(
        withData: kIsWeb,
        withReadStream: !kIsWeb,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content:
                  Text('Unable to open the file picker. Please try again.')),
        );
      }
      return;
    }
    if (!mounted ||
        result == null ||
        result.files.isEmpty ||
        _uploading ||
        ref.read(authProvider).user?.id != userId) {
      return;
    }
    final picked = result.files.single;
    if (picked.size <= 0 || picked.size > PortalRepository.maxUploadBytes) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please choose a non-empty file up to 25 MB.')),
        );
      }
      return;
    }

    setState(() => _uploading = true);
    try {
      final stream = picked.readStream ??
          (picked.bytes == null
              ? null
              : Stream<List<int>>.value(picked.bytes!));
      if (stream == null) throw StateError('Unable to read this file.');
      await ref
          .read(portalRepositoryProvider)
          .uploadDocument(stream, picked.size, picked.name);
      if (!mounted) return;
      ref.invalidate(portalSnapshotProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Document uploaded securely.')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppServices.friendlyErrorMessage(e,
                  fallback: 'Upload failed. Please try again.'))),
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _downloadDocument(PortalDocument doc) async {
    try {
      final url = await ref
          .read(portalRepositoryProvider)
          .getDocumentDownloadUrl(doc.id);
      final opened = await AppServices.instance.openExternalUrl(url);
      if (!opened && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'No browser or viewer app available to open this document.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppServices.friendlyErrorMessage(e,
                  fallback: 'Could not download document.'))),
        );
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
        child: RefreshIndicator(
          onRefresh: () => _refreshPortal(ref),
          child: docsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SyncognixErrorCard(
                  message: AppServices.friendlyErrorMessage(e,
                      fallback: 'Could not load documents.'),
                  onRetry: () => _refreshPortal(ref),
                ),
              ],
            ),
            data: (docs) => docs.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(32),
                    children: [
                      Center(
                        child: Text(
                          'No documents shared yet.',
                          style: TextStyle(
                              color: SyncognixColors.textSecondary(context)),
                        ),
                      ),
                    ],
                  )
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
                            Icon(Icons.description_outlined,
                                color: SyncognixColors.brandAccent(context)),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(d.name,
                                      style: TextStyle(
                                          color: SyncognixColors.textPrimary(
                                              context),
                                          fontWeight: FontWeight.w600)),
                                  if (d.category != null)
                                    Text(d.category!,
                                        style: TextStyle(
                                            color:
                                                SyncognixColors.textSecondary(
                                                    context),
                                            fontSize: 12)),
                                ],
                              ),
                            ),
                            Icon(Icons.download_rounded,
                                color: SyncognixColors.accentLabel(context),
                                size: 20),
                          ],
                        ),
                      );
                    },
                  ),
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
        child: RefreshIndicator(
          onRefresh: () => _refreshPortal(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
            children: [
              SyncognixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.shop_rounded,
                            color: SyncognixColors.brandAccent(context)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Google Play Billing & Subscriptions',
                            style: TextStyle(
                              color: SyncognixColors.textPrimary(context),
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'All in-app plans, renewals, and payment methods are secured and managed natively through Google Play.',
                      style: TextStyle(
                          color: SyncognixColors.textSecondary(context),
                          fontSize: 13.5),
                    ),
                    const SizedBox(height: 12),
                    SyncognixPrimaryButton(
                      label: 'Manage Subscriptions in Google Play',
                      icon: Icons.open_in_new_rounded,
                      fullWidth: true,
                      onPressed: () => AppServices.instance.openExternalUrl(
                        GooglePlayBillingNotifier.playSubscriptionsUrl,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SyncognixOutlineButton(
                      label: 'Restore Google Play Purchases',
                      icon: Icons.restore_rounded,
                      fullWidth: true,
                      onPressed: () async {
                        final err = await ref
                            .read(playBillingProvider.notifier)
                            .restorePurchases();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              err ??
                                  'Checked Google Play for previous purchases.',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                  eyebrow: 'Engagement plans', title: 'Active Subscriptions'),
              const SizedBox(height: 10),
              subsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => SyncognixErrorCard(
                  message: AppServices.friendlyErrorMessage(e,
                      fallback: 'Could not load subscriptions.'),
                  onRetry: () => _refreshPortal(ref),
                ),
                data: (subs) => subs.isEmpty
                    ? SyncognixCard(
                        child: Text(
                            'No active recurring subscriptions on this account.',
                            style: TextStyle(
                                color: SyncognixColors.textSecondary(context))))
                    : Column(
                        children: subs
                            .map((s) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: SyncognixCard(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(s.planName,
                                                  style: TextStyle(
                                                      color: SyncognixColors
                                                          .textPrimary(context),
                                                      fontWeight:
                                                          FontWeight.w700)),
                                              Text(
                                                  s.amountUsd > 0
                                                      ? '\$${s.amountUsd.toStringAsFixed(0)}/${s.interval}'
                                                      : 'Google Play · ${s.interval}',
                                                  style: TextStyle(
                                                      color: SyncognixColors
                                                          .brandAccent(context),
                                                      fontWeight:
                                                          FontWeight.w700)),
                                            ],
                                          ),
                                        ),
                                        Flexible(
                                            child: SyncognixBadge(
                                                label: s.status.toUpperCase())),
                                      ],
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
              ),
              const SizedBox(height: 22),
              const SectionHeader(
                  eyebrow: 'Invoices', title: 'Invoice History'),
              const SizedBox(height: 12),
              invoicesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => SyncognixErrorCard(
                  message: AppServices.friendlyErrorMessage(e,
                      fallback: 'Could not load invoices.'),
                  onRetry: () => _refreshPortal(ref),
                ),
                data: (invoices) => invoices.isEmpty
                    ? SyncognixCard(
                        child: Text('No invoices found on this account.',
                            style: TextStyle(
                                color: SyncognixColors.textSecondary(context))))
                    : Column(
                        children: invoices
                            .map((inv) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: SyncognixCard(
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                  'Invoice #${inv.invoiceNumber}',
                                                  style: TextStyle(
                                                      color: SyncognixColors
                                                          .textPrimary(context),
                                                      fontWeight:
                                                          FontWeight.w700)),
                                              Text(
                                                  '\$${inv.amountUsd.toStringAsFixed(2)} USD',
                                                  style: TextStyle(
                                                      color: SyncognixColors
                                                          .brandAccent(context),
                                                      fontWeight:
                                                          FontWeight.w700)),
                                            ],
                                          ),
                                        ),
                                        if (inv.status != 'paid' &&
                                            inv.paymentUrl != null &&
                                            inv.paymentUrl!.isNotEmpty)
                                          TextButton(
                                            onPressed: () => AppServices
                                                .instance
                                                .openExternalUrl(
                                                    inv.paymentUrl!),
                                            child: Text('Pay now',
                                                style: TextStyle(
                                                    color: SyncognixColors
                                                        .brandAccent(context),
                                                    fontWeight:
                                                        FontWeight.w700)),
                                          )
                                        else
                                          Flexible(
                                              child: SyncognixBadge(
                                                  label: inv.status
                                                      .toUpperCase())),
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
        child: RefreshIndicator(
          onRefresh: () => _refreshPortal(ref),
          child: notifAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => ListView(
              padding: const EdgeInsets.all(20),
              children: [
                SyncognixErrorCard(
                  message: AppServices.friendlyErrorMessage(e,
                      fallback: 'Could not load notifications.'),
                  onRetry: () => _refreshPortal(ref),
                ),
              ],
            ),
            data: (list) => list.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(32),
                    children: [
                      Center(
                        child: Text(
                          'You are all caught up — no new notifications.',
                          style: TextStyle(
                              color: SyncognixColors.textSecondary(context)),
                        ),
                      ),
                    ],
                  )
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
                            try {
                              await ref
                                  .read(portalRepositoryProvider)
                                  .markNotificationRead(n.id);
                              if (context.mounted) {
                                ref.invalidate(portalSnapshotProvider);
                              }
                            } catch (_) {
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Could not mark this notification as read.')));
                              }
                            }
                          }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                    child: Text(n.title,
                                        style: TextStyle(
                                            color: SyncognixColors.textPrimary(
                                                context),
                                            fontWeight: FontWeight.w700))),
                                Flexible(
                                    child: SyncognixBadge(label: n.category)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(n.body,
                                style: TextStyle(
                                    color:
                                        SyncognixColors.textSecondary(context),
                                    fontSize: 13.5)),
                          ],
                        ),
                      );
                    },
                  ),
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
  bool _submitting = false;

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
      appBar: AppBar(
          title: const Text('Client Support', overflow: TextOverflow.ellipsis),
          actions: const [SyncPulseFloatingButton()]),
      body: ResponsiveContent(
        child: RefreshIndicator(
          onRefresh: () => _refreshPortal(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              const SyncognixBadge(label: '24/7 Human support'),
              const SizedBox(height: 12),
              Text(
                auth.isAuthenticated
                    ? 'Support Tickets'
                    : 'Client Support Center',
                style: Theme.of(context)
                    .textTheme
                    .headlineMedium
                    ?.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 8),
              Text(
                'Get help signing in, finding invoices, managing renewals, and tracking projects.',
                style: TextStyle(
                    color: SyncognixColors.textSecondary(context),
                    fontSize: 14),
              ),
              const SizedBox(height: 18),
              if (auth.isAuthenticated) ...[
                SyncognixCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Open a Support Ticket',
                          style: TextStyle(
                              color: SyncognixColors.textPrimary(context),
                              fontWeight: FontWeight.w700,
                              fontSize: 16)),
                      const SizedBox(height: 12),
                      TextField(
                          controller: _subjectCtrl,
                          maxLength: 140,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                              labelText: 'Subject',
                              hintText: 'Project or invoice reference')),
                      const SizedBox(height: 10),
                      TextField(
                          controller: _msgCtrl,
                          maxLength: 2400,
                          maxLines: 3,
                          decoration: const InputDecoration(
                              labelText: 'Message',
                              hintText:
                                  'Describe what happened and what you expected')),
                      const SizedBox(height: 14),
                      SyncognixPrimaryButton(
                        label: 'Submit Support Ticket',
                        loading: _submitting,
                        fullWidth: true,
                        onPressed: () async {
                          if (_subjectCtrl.text.trim().length < 3 ||
                              _msgCtrl.text.trim().length < 5) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text(
                                      'Enter a subject of at least 3 characters and a message of at least 5.')),
                            );
                            return;
                          }
                          setState(() => _submitting = true);
                          try {
                            await ref
                                .read(portalRepositoryProvider)
                                .createTicket(
                                  subject: _subjectCtrl.text,
                                  message: _msgCtrl.text,
                                );
                            if (!mounted) return;
                            _subjectCtrl.clear();
                            _msgCtrl.clear();
                            ref.invalidate(portalSnapshotProvider);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content:
                                          Text('Support ticket submitted.')));
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(
                                        AppServices.friendlyErrorMessage(e,
                                            fallback:
                                                'Could not submit ticket.'))),
                              );
                            }
                          } finally {
                            if (mounted) setState(() => _submitting = false);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                ref.watch(portalTicketsProvider).when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => SyncognixErrorCard(
                        message: AppServices.friendlyErrorMessage(e,
                            fallback: 'Could not load support tickets.'),
                        onRetry: () => _refreshPortal(ref),
                      ),
                      data: (tickets) => Column(
                        children: tickets
                            .map((t) => Padding(
                                  padding: const EdgeInsets.only(bottom: 10),
                                  child: SyncognixCard(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                                child: Text(t.subject,
                                                    style: TextStyle(
                                                        color: SyncognixColors
                                                            .textPrimary(
                                                                context),
                                                        fontWeight:
                                                            FontWeight.w700))),
                                            Flexible(
                                                child: SyncognixBadge(
                                                    label: t.status)),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Text(t.message,
                                            style: TextStyle(
                                                color: SyncognixColors
                                                    .textSecondary(context),
                                                fontSize: 13)),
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
                onTap: () => AppServices.instance
                    .openExternalUrl('mailto:${AppConfig.supportEmail}'),
                child: Row(
                  children: [
                    Icon(Icons.email_outlined,
                        color: SyncognixColors.brandAccent(context)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Direct Support Email',
                              style: TextStyle(
                                  color: SyncognixColors.textPrimary(context),
                                  fontWeight: FontWeight.w600)),
                          Text(AppConfig.supportEmail,
                              style: TextStyle(
                                  color: SyncognixColors.accentLabel(context),
                                  fontSize: 13)),
                        ],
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

class AccountTabScreen extends ConsumerWidget {
  const AccountTabScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authProvider);
    final appearance = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account & Settings'),
        actions: const [SyncPulseFloatingButton()],
      ),
      body: ResponsiveContent(
        maxWidth: 760,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            if (auth.user?.role == 'admin')
              Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: FilledButton.icon(
                      onPressed: () => context.push('/portal/admin'),
                      icon: const Icon(Icons.admin_panel_settings_outlined),
                      label: const Text('Admin dashboard'))),
            DropdownButtonFormField<ThemeMode>(
              key: ValueKey(appearance),
              initialValue: appearance,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Appearance'),
              items: const [
                DropdownMenuItem(
                    value: ThemeMode.system, child: Text('Device default')),
                DropdownMenuItem(value: ThemeMode.light, child: Text('Light')),
                DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark')),
              ],
              onChanged: (mode) {
                if (mode != null) {
                  ref.read(themeModeProvider.notifier).setThemeMode(mode);
                }
              },
            ),
            const SizedBox(height: 14),
            SyncognixCard(
              highlighted: auth.isAuthenticated,
              child: Row(
                children: [
                  const SyncognixMark(size: 52, showContainer: true),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          auth.isAuthenticated
                              ? (auth.user?.email ?? 'Authenticated Client')
                              : 'Public Visitor',
                          style: TextStyle(
                              color: SyncognixColors.textPrimary(context),
                              fontWeight: FontWeight.w700,
                              fontSize: 16),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          auth.isAuthenticated
                              ? 'Syncognix Client Portal'
                              : 'Sign in to access your projects & invoices',
                          style: TextStyle(
                              color: SyncognixColors.textSecondary(context),
                              fontSize: 12.5),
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
              _SettingsLink('Edit Profile', Icons.badge_outlined,
                  () => _showProfileDialog(context, ref)),
              _SettingsLink('Change Password', Icons.lock_reset_outlined,
                  () => context.push('/auth/update-password')),
              _SettingsLink('Notifications', Icons.notifications_outlined,
                  () => context.push('/portal/notifications')),
              if (!kIsWeb) ...[
                SyncognixCard(
                  padding: EdgeInsets.zero,
                  child: SwitchListTile(
                    activeThumbColor: SyncognixColors.brandAccent(context),
                    title: Text('Device lock',
                        style: TextStyle(
                            color: SyncognixColors.textPrimary(context),
                            fontWeight: FontWeight.w600)),
                    subtitle: Text(
                        'Unlock with biometrics or your screen lock when you return.',
                        style: TextStyle(
                            color: SyncognixColors.textSecondary(context),
                            fontSize: 12.5)),
                    value: auth.biometricEnabled,
                    onChanged: (v) async {
                      if (v) {
                        final available =
                            await AppServices.instance.canUseBiometrics();
                        if (!available) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Biometric or device screen lock is not set up on this device.'),
                              ),
                            );
                          }
                          return;
                        }
                      }
                      final verified = await AppServices.instance
                          .authenticateWithBiometrics();
                      if (!context.mounted || !verified) return;
                      await ref
                          .read(authProvider.notifier)
                          .setBiometricEnabled(v);
                    },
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
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: TextButton.icon(
                  onPressed: auth.loading
                      ? null
                      : () => _showDeleteAccountDialog(context, ref),
                  icon: const Icon(Icons.delete_forever_outlined,
                      color: SyncognixColors.danger, size: 19),
                  label: const Text(
                    'Delete Account & Data',
                    style: TextStyle(
                        color: SyncognixColors.danger,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 22),
            Text('COMPANY & LEGAL',
                style: TextStyle(
                    color: SyncognixColors.brandAccent(context),
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1)),
            const SizedBox(height: 10),
            _SettingsLink('About Syncognix', Icons.groups_outlined,
                () => context.push('/about')),
            _SettingsLink('How We Work', Icons.route_outlined,
                () => context.push('/how-we-work')),
            _SettingsLink('Business Solutions', Icons.lightbulb_outline,
                () => context.push('/solutions')),
            _SettingsLink('Engagement Plans', Icons.layers_outlined,
                () => context.push('/plans')),
            _SettingsLink('Exclusive Offers', Icons.local_offer_outlined,
                () => context.push('/exclusive-offers')),
            _SettingsLink('Privacy Policy', Icons.privacy_tip_outlined,
                () => context.push('/legal/privacy')),
            _SettingsLink('Terms of Service', Icons.gavel_outlined,
                () => context.push('/legal/terms')),
            _SettingsLink('Return Policy', Icons.assignment_return_outlined,
                () => context.push('/legal/refunds')),
            _SettingsLink('Service Delivery Policy', Icons.verified_outlined,
                () => context.push('/legal/delivery')),
          ],
        ),
      ),
    );
  }

  void _showProfileDialog(BuildContext context, WidgetRef ref) {
    final userMeta = ref.read(authProvider).user?.userMetadata ?? {};
    showDialog<void>(
      context: context,
      builder: (_) => _EditProfileDialog(
        initialFirst: userMeta['first_name']?.toString() ?? '',
        initialLast: userMeta['last_name']?.toString() ?? '',
        initialCompany: userMeta['company_name']?.toString() ?? '',
        onSave: (first, last, company) async {
          final updated =
              await ref.read(portalRepositoryProvider).updateUserProfile(
                    firstName: first,
                    lastName: last,
                    companyName: company,
                  );
          if (!context.mounted) return;
          if (updated != null) {
            ref.read(authProvider.notifier).syncUser(updated);
          }
          ref.invalidate(portalSnapshotProvider);
        },
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context, WidgetRef ref) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SyncognixColors.cardBg(ctx),
        title: Text(
          'Delete Syncognix Account?',
          style: TextStyle(
              color: SyncognixColors.textPrimary(ctx),
              fontWeight: FontWeight.w700),
        ),
        content: Text(
          'This will permanently delete your Syncognix Client Portal account, profile, uploaded documents, notifications, and support history. Billing and invoice records required for tax or legal compliance may be retained as required by law.\n\nThis action cannot be undone.',
          style: TextStyle(
              color: SyncognixColors.textSecondary(ctx),
              fontSize: 13.5,
              height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final result =
                  await ref.read(authProvider.notifier).deleteAccount();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(result.message)),
              );
            },
            child: const Text(
              'Delete Permanently',
              style: TextStyle(
                  color: SyncognixColors.danger, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final String initialFirst;
  final String initialLast;
  final String initialCompany;
  final Future<void> Function(String first, String last, String company) onSave;

  const _EditProfileDialog({
    required this.initialFirst,
    required this.initialLast,
    required this.initialCompany,
    required this.onSave,
  });

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _firstCtrl;
  late final TextEditingController _lastCtrl;
  late final TextEditingController _compCtrl;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _firstCtrl = TextEditingController(text: widget.initialFirst);
    _lastCtrl = TextEditingController(text: widget.initialLast);
    _compCtrl = TextEditingController(text: widget.initialCompany);
  }

  @override
  void dispose() {
    _firstCtrl.dispose();
    _lastCtrl.dispose();
    _compCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: SyncognixColors.cardBg(context),
      title: Text('Update Profile',
          style: TextStyle(color: SyncognixColors.textPrimary(context))),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
              controller: _firstCtrl,
              decoration: const InputDecoration(labelText: 'First name')),
          const SizedBox(height: 10),
          TextField(
              controller: _lastCtrl,
              decoration: const InputDecoration(labelText: 'Last name')),
          const SizedBox(height: 10),
          TextField(
              controller: _compCtrl,
              decoration: const InputDecoration(labelText: 'Company')),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  try {
                    await widget.onSave(
                        _firstCtrl.text, _lastCtrl.text, _compCtrl.text);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Profile updated.')),
                      );
                    }
                  } catch (e) {
                    if (mounted) setState(() => _saving = false);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                            content: Text(AppServices.friendlyErrorMessage(e,
                                fallback: 'Could not update profile.'))),
                      );
                    }
                  }
                },
          child: Text(
            _saving ? 'Saving...' : 'Save',
            style: TextStyle(
                color: SyncognixColors.brandAccent(context),
                fontWeight: FontWeight.w700),
          ),
        ),
      ],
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
            Expanded(
                child: Text(title,
                    style: TextStyle(
                        color: SyncognixColors.textPrimary(context),
                        fontWeight: FontWeight.w500))),
            Icon(Icons.chevron_right_rounded,
                color: SyncognixColors.textSecondary(context), size: 18),
          ],
        ),
      ),
    );
  }
}
