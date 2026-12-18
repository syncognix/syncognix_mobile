import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/app_services.dart';
import '../../core/services/syncognix_api_client.dart';
import '../auth/providers/auth_provider.dart';
part 'admin_editor.dart';

typedef Json = Map<String, dynamic>;
const sections = {
  'overview': ('Admin dashboard', Icons.space_dashboard_outlined, ''),
  'support': ('Support', Icons.forum_outlined, 'openTickets'),
  'requests': ('Service requests', Icons.inbox_outlined, 'newRequests'),
  'intakes': ('Intakes', Icons.assignment_outlined, 'activeIntakes'),
  'inbox': ('Contact inbox', Icons.mail_outline, 'unhandledContacts'),
  'clients': ('Clients', Icons.business_outlined, 'organizations'),
  'projects': ('Projects', Icons.layers_outlined, 'liveProjects'),
  'services': ('Service delivery', Icons.inventory_2_outlined, ''),
  'briefs': ('Briefings', Icons.article_outlined, 'readyBriefs'),
  'payments': ('Payments', Icons.payments_outlined, ''),
  'invoices': ('Invoice emails', Icons.receipt_long_outlined, ''),
  'disputes': ('Disputes', Icons.balance_outlined, ''),
  'coupons': ('Promotions', Icons.local_offer_outlined, ''),
};
String label(String key) {
  final s = key
      .replaceAll('_', ' ')
      .replaceAllMapped(RegExp('[A-Z]'), (m) => ' ${m[0]!.toLowerCase()}');
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

String display(dynamic v) {
  if (v is bool) return v ? 'Yes' : 'No';
  if (v is List) return v.map(display).join('\n');
  if (v is Map) {
    return v.entries
        .where((e) => e.value != null && e.key != 'id')
        .map((e) => '${label(e.key)} · ${display(e.value)}')
        .join('\n');
  }
  final text = v?.toString() ?? '';
  if (text.length > 15 && text.contains('T')) {
    final d = DateTime.tryParse(text)?.toLocal();
    if (d != null) return d.toString().substring(0, 16);
  }
  return text;
}

String titleOf(Json r) {
  for (final k in [
    'subject',
    'name',
    'title',
    'service_name',
    'item_name',
    'code',
    'payment_id',
    'whop_payment_id'
  ]) {
    if (display(r[k]).isNotEmpty) return display(r[k]);
  }
  return 'Record';
}

class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    if (user == null || user.role != 'admin') {
      return Scaffold(
          appBar: AppBar(),
          body: const Center(child: Text('Administrator access required.')));
    }
    return AdminWorkspace(
        key: ValueKey(user.id), api: AppServices.instance.api);
  }
}

class AdminWorkspace extends StatefulWidget {
  final SyncognixApiClient api;
  const AdminWorkspace({super.key, required this.api});
  @override
  State<AdminWorkspace> createState() => AdminWorkspaceState();
}

class AdminWorkspaceState extends State<AdminWorkspace> {
  String filter = '';
  String section = 'overview', query = '', error = '';
  int page = 1, serial = 0;
  Json? data, selected;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load(
      {String? area, int? number, String? search, String? status}) async {
    final id = ++serial;
    setState(() {
      if (area != null) {
        section = area;
        filter = '';
        query = '';
      }
      filter = status ?? filter;
      page = number ??
          (status != null || area != null || search != null ? 1 : page);
      query = search ?? query;
      selected = null;
      data = null;
      error = '';
      busy = true;
    });
    try {
      final result = await widget.api.getJson(Uri(
          path: '/admin',
          queryParameters: {
            'section': section,
            'page': '$page',
            'status': filter,
            'q': query
          }).toString());
      if (!mounted || id != serial) return;
      setState(() {
        data = result;
        busy = false;
      });
    } catch (e) {
      if (!mounted || id != serial) return;
      setState(() {
        busy = false;
        error = e is ApiException
            ? e.message
            : 'Unable to connect. Check your network.';
      });
    }
  }

  void back() {
    if (selected != null) {
      setState(() => selected = null);
    } else if (section != 'overview') {
      load(area: 'overview');
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/projects');
    }
  }

  Future<void> edit(Task task) async {
    final result = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => AdminEditor(task: task, api: widget.api)));
    if (!mounted || result == null) return;
    if (result) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Saved successfully')));
    }
    await load();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 880;
    final theme = Theme.of(context);
    final current = sections[section]!;
    return PopScope(
        canPop: selected == null && section == 'overview' && context.canPop(),
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) back();
        },
        child: Scaffold(
            appBar: AppBar(
                leading: BackButton(onPressed: back),
                title: Text(current.$1),
                actions: [
                  IconButton(
                      tooltip: 'Refresh',
                      onPressed: busy ? null : () => load(),
                      icon: const Icon(Icons.refresh)),
                ]),
            body: SafeArea(
                child: Row(children: [
              if (wide)
                SizedBox(
                    width: 252,
                    child:
                        ListView(padding: const EdgeInsets.all(12), children: [
                      for (final e in sections.entries)
                        ListTile(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18)),
                            selected: section == e.key,
                            selectedTileColor:
                                theme.colorScheme.secondaryContainer,
                            leading: Icon(e.value.$2),
                            title: Text(e.value.$1),
                            onTap: () => load(area: e.key))
                    ])),
              Expanded(
                  child: Center(
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 840),
                          child: busy
                              ? const Center(child: CircularProgressIndicator())
                              : error.isNotEmpty
                                  ? Center(
                                      child: ListView(
                                          shrinkWrap: true,
                                          padding: const EdgeInsets.all(24),
                                          children: [
                                          Text(error),
                                          FilledButton(
                                              onPressed: () => load(),
                                              child: const Text('Retry'))
                                        ]))
                                  : selected != null
                                      ? details(selected!)
                                      : RefreshIndicator(
                                          onRefresh: () => load(),
                                          child: listing(data!)))))
            ]))));
  }

  Widget listing(Json d) {
    final theme = Theme.of(context), c = theme.colorScheme;
    final counts = d['counts'] as Json? ?? {};
    final rows = (d['rows'] as List).cast<Json>();
    final total = d['pages'] ?? 1;
    final create = creation(section, d);
    final filters = const {
      'clients': 'active paused archived',
      'intakes':
          'due active draft submitted qualified contacted converted closed spam',
      'support':
          'urgent active open in_progress waiting_client resolved closed',
      'projects':
          'attention live onboarding planning active review paused complete',
      'services': 'live pending onboarding active paused complete cancelled',
      'requests': 'open new reviewing quoted approved declined',
      'briefs': 'current draft ready sent acknowledged archived',
      'inbox': 'open handled',
    }[section];
    return ListView(
        key: PageStorageKey('$section/$filter/$page/$query'),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          if (section == 'overview') ...[
            Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: LinearGradient(
                        colors: [c.primaryContainer, c.tertiaryContainer])),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Needs attention',
                          style: theme.textTheme.headlineSmall?.copyWith(
                              color: c.onPrimaryContainer,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      for (final item in const [
                        ('urgent', 'urgent tickets', 'support'),
                        ('followUpDue', 'follow-ups due', 'intakes'),
                        ('attentionProjects', 'projects at risk', 'projects')
                      ])
                        ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: Text(display(counts[item.$1]),
                                style: theme.textTheme.titleLarge),
                            title: Text(item.$2),
                            trailing: const Icon(Icons.arrow_forward_rounded),
                            onTap: () => load(
                                area: item.$3,
                                status: const {
                                  "urgent": "urgent",
                                  "followUpDue": "due",
                                  "attentionProjects": "attention"
                                }[item.$1]))
                    ])),
            const SizedBox(height: 18),
            LayoutBuilder(builder: (_, box) {
              final n = box.maxWidth >= 670
                  ? 3
                  : box.maxWidth >= 320 &&
                          MediaQuery.textScalerOf(context).scale(14) < 19
                      ? 2
                      : 1;
              return Wrap(spacing: 10, runSpacing: 10, children: [
                for (final e in sections.entries.skip(1))
                  SizedBox(
                      width: (box.maxWidth - 10 * (n - 1)) / n,
                      child: Card(
                          margin: EdgeInsets.zero,
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                              onTap: () => load(area: e.key),
                              child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(e.value.$2, color: c.primary),
                                        const SizedBox(height: 12),
                                        Text(e.value.$1,
                                            style: theme.textTheme.titleMedium),
                                        Text(
                                            e.value.$3.isEmpty
                                                ? 'View all'
                                                : '${display(counts[e.value.$3])} ${label(e.value.$3).toLowerCase()}',
                                            style: theme.textTheme.bodySmall)
                                      ])))))
              ]);
            }),
            const SizedBox(height: 24),
            Text('Recent activity', style: theme.textTheme.titleLarge)
          ] else ...[
            if (create != null)
              FilledButton.icon(
                  onPressed: () => edit(create),
                  icon: const Icon(Icons.add),
                  label: Text(create.title)),
            if (filters != null)
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: DropdownButtonFormField<String>(
                      initialValue: filter,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Filter'),
                      items: [
                        const DropdownMenuItem(
                            value: '', child: Text('All records')),
                        for (final value in filters.split(' '))
                          DropdownMenuItem(
                              value: value, child: Text(label(value)))
                      ],
                      onChanged: (value) => load(status: value))),
            if (section == 'clients' || section == 'payments')
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: TextFormField(
                      initialValue: query,
                      textInputAction: TextInputAction.search,
                      onFieldSubmitted: (value) => load(search: value.trim()),
                      decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.search),
                          hintText: 'Search $section',
                          suffixIcon: query.isEmpty
                              ? null
                              : IconButton(
                                  icon: const Icon(Icons.clear),
                                  onPressed: () => load(search: ''))))),
            if (d['total'] != null)
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text('${display(d['total'])} records',
                      style: theme.textTheme.labelLarge)),
          ],
          if (rows.isEmpty)
            const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('No records to show.'))),
          for (final row in rows)
            Card(
                child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    title: Text(titleOf(row),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                        [
                          for (final k in [
                            'client',
                            'organization_name',
                            'status',
                            'priority',
                            'email',
                            'billing_email',
                            'amount_total',
                            'currency',
                            'created_at'
                          ])
                            if (row[k] != null)
                              display(row[k]).replaceAll('_', ' ')
                        ].join(' · '),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis),
                    trailing: section == 'overview'
                        ? null
                        : const Icon(Icons.chevron_right),
                    onTap: section == 'overview'
                        ? null
                        : () => setState(() => selected = row))),
          if (total > 1)
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              IconButton(
                  tooltip: 'Previous',
                  onPressed: page > 1 ? () => load(number: page - 1) : null,
                  icon: const Icon(Icons.arrow_back)),
              Text('$page / $total'),
              IconButton(
                  tooltip: 'Next',
                  onPressed: page < total ? () => load(number: page + 1) : null,
                  icon: const Icon(Icons.arrow_forward))
            ])
        ]);
  }

  Widget details(Json r) {
    final t = Theme.of(context);
    return ListView(padding: const EdgeInsets.all(20), children: [
      SelectableText(titleOf(r), style: t.textTheme.headlineSmall),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 6, children: [
        for (final task in tasks(section, r, data!))
          FilledButton.tonal(
              onPressed: () => edit(task), child: Text(task.title))
      ]),
      for (final e in r.entries)
        if (!['id', 'organization_id', 'project_id'].contains(e.key) &&
            display(e.value).isNotEmpty) ...[
          const Divider(height: 30),
          Text(label(e.key),
              style: t.textTheme.labelLarge
                  ?.copyWith(color: t.colorScheme.primary)),
          const SizedBox(height: 6),
          if (e.value is List)
            for (final v in e.value)
              Card(
                  child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SelectableText(display(v)),
                            if (e.key == 'milestones')
                              TextButton(
                                  onPressed: () => edit(milestone(r, v)),
                                  child: const Text('Edit milestone'))
                          ])))
          else
            SelectableText(display(e.value)),
        ],
      const SizedBox(height: 36)
    ]);
  }
}
