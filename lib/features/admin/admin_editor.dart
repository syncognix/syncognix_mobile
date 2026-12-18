part of 'admin_screen.dart';

class Task {
  final String action, title;
  final List<String> fields;
  final Json initial;
  final Map<String, String> fixed;
  final Map<String, List<Json>> choices;
  final String? warning;
  Task(this.action, this.title, this.fields,
      {this.initial = const {},
      this.fixed = const {},
      this.choices = const {},
      this.warning});
}

List<Json> values(String list) =>
    list.split(' ').map<Json>((e) => {'id': e, 'name': label(e)}).toList();
List<Json> options(Json d, String key) => (d[key] as List).cast<Json>();
Task? creation(String area, Json d) => switch (area) {
      'projects' => Task('createProject', 'New project', [
          'organization_id',
          'name',
          'summary',
          'current_phase',
          'start_date',
          'due_date'
        ], choices: {
          'organization_id': options(d, 'organizations')
        }),
      'briefs' => Task('createBrief', 'New briefing', [
          'organization_id',
          'project_id',
          'title',
          'summary',
          'period_start',
          'period_end',
          'achievements',
          'next_steps',
          'risks',
          'decisions_needed'
        ], choices: {
          'organization_id': options(d, 'organizations'),
          'project_id': options(d, 'projects')
        }),
      'coupons' => Task(
          'createPromotionCode',
          'New promotion',
          [
            'code',
            'discount_type',
            'discount_value',
            'duration',
            'duration_months',
            'max_redemptions',
            'expires_at',
            'first_time_transaction',
            'scopes'
          ],
          choices: {
            'discount_type': values('percent fixed'),
            'duration': values('once forever repeating'),
            'scopes': options(d, 'scopes')
          },
          warning: 'This will create a live discount.'),
      _ => null
    };
Task milestone(Json r, [Json? m]) => Task(
    m == null ? 'createProjectMilestone' : 'updateProjectMilestone',
    m == null ? 'Add milestone' : 'Edit milestone',
    ['title', 'description', 'status', 'sort_order', 'due_date'],
    initial: m ?? {'status': 'upcoming'},
    choices: {'status': values('upcoming in_progress review complete blocked')},
    fixed: {'project_id': r['id'], if (m != null) 'milestone_id': m['id']});
List<Task> tasks(String section, Json r, Json d) {
  final id = r['id'] ?? r['payment_id'];
  switch (section) {
    case 'projects':
      return [
        Task(
            'updateProjectProgress',
            'Update progress',
            [
              'status',
              'health',
              'progress',
              'current_phase',
              'update_title',
              'update_summary'
            ],
            fixed: {'project_id': id},
            initial: r,
            choices: {
              'status':
                  values('onboarding planning active review paused complete'),
              'health': values('on_track at_risk blocked complete')
            },
            warning: 'Progress and any update will be visible to the client.'),
        milestone(r)
      ];
    case 'support':
      return [
        if (r['status'] != 'closed') ...[
          Task('replyToSupportTicket', 'Reply to client', ['message'],
              fixed: {'ticket_id': id},
              warning: 'This reply will be visible to the client.'),
          Task('replyToSupportTicket', 'Internal note', ['message'],
              fixed: {'ticket_id': id, 'internal_note': 'on'})
        ],
        Task('updateTicketStatus', 'Change status', ['status'],
            fixed: {'ticket_id': id},
            initial: r,
            choices: {
              'status':
                  values('open in_progress waiting_client resolved closed')
            })
      ];
    case 'services':
    case 'requests':
      final service = section == 'services';
      return [
        Task(
            service ? 'updateServiceDelivery' : 'reviewServiceRequest',
            service ? 'Update delivery' : 'Review request',
            [
              'status',
              'project_id',
              if (!service) ...['quoted_amount', 'staff_note']
            ],
            fixed: {(service ? 'service_id' : 'request_id'): id},
            initial: r,
            choices: {
              'status': values(service
                  ? 'pending onboarding active paused complete'
                  : 'new reviewing quoted approved declined'),
              'project_id': options(d, 'projects')
            },
            warning: 'This change will notify the client.')
      ];
    case 'briefs':
      return [
        Task('sendBriefEmail', 'Send briefing', ['recipient_email'],
            initial: r,
            fixed: {'brief_id': id},
            warning: 'Check the recipient before sharing this briefing.')
      ];
    case 'intakes':
      return [
        Task('updateIntake', 'Manage intake',
            ['status', 'follow_up_at', 'internal_notes'],
            initial: r,
            fixed: {'intake_id': id},
            choices: {
              'status': values(
                  'draft submitted qualified contacted converted closed spam')
            })
      ];
    case 'invoices':
      return [
        if (r['status'] != 'sent')
          Task('retryInvoiceEmail', 'Retry invoice email', [],
              initial: r,
              fixed: {'payment_id': id},
              warning: 'Send the invoice to the billing recipient?')
      ];
    case 'coupons':
      return [
        if (r['status'] == 'active')
          Task('deactivatePromotionCode', 'Deactivate code', [],
              initial: r,
              fixed: {'promotion_id': id},
              warning: 'Customers will no longer be able to use this code.'),
        if (r['uses'] == 0)
          Task('deletePromotionCode', 'Delete unused code', [],
              initial: r,
              fixed: {'promotion_id': id},
              warning: 'This permanently deletes the unused code.')
      ];
    default:
      return [];
  }
}

class AdminEditor extends StatefulWidget {
  final Task task;
  final SyncognixApiClient api;
  const AdminEditor({super.key, required this.task, required this.api});
  @override
  State<AdminEditor> createState() => _AdminEditorState();
}

class _AdminEditorState extends State<AdminEditor> {
  Task get task => widget.task;
  late final fields = <String, String>{
    for (final k in task.fields) k: displayValue(k)
  };
  final scopes = <String>{};
  bool saving = false;
  String error = '';
  String displayValue(String k) {
    final v = task.initial[k]?.toString() ?? '';
    return k.endsWith('_date') && v.length >= 10 ? v.substring(0, 10) : v;
  }

  Future<void> save() async {
    if (saving) return;
    if (task.warning != null) {
      final accepted = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
                  title: Text(task.title),
                  content: SingleChildScrollView(
                      child: Text([
                    task.warning!,
                    if (task.initial.isNotEmpty) titleOf(task.initial),
                    if (fields.containsKey('recipient_email'))
                      fields['recipient_email']!,
                    if (task.fields.contains('scopes'))
                      scopes.isEmpty
                          ? 'All eligible packages'
                          : '${scopes.length} selected packages'
                  ].join('\n'))),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Cancel')),
                    FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Confirm'))
                  ]));
      if (!mounted || accepted != true) return;
    }
    setState(() {
      saving = true;
      error = '';
    });
    try {
      await widget.api.postJson('/admin', {
        'action': task.action,
        'fields': {
          ...task.fixed,
          ...fields,
          if (task.fields.contains('scopes')) 'scopes': scopes.toList()
        }
      });
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException && (e.statusCode == 401 || e.statusCode == 403)) {
        Navigator.pop(context, false);
        return;
      }
      setState(() {
        saving = false;
        error = e is ApiException
            ? e.message
            : 'Connection interrupted. Check the record before trying again.';
      });
    }
  }

  Future<void> date(String k) async {
    final old = DateTime.tryParse(fields[k]!)?.toLocal() ?? DateTime.now();
    final day = await showDatePicker(
        context: context,
        initialDate: old,
        firstDate: DateTime(1900),
        lastDate: DateTime(2200));
    if (!mounted || day == null) return;
    if (k.endsWith('_at')) {
      final time = await showTimePicker(
          context: context, initialTime: TimeOfDay.fromDateTime(old));
      if (!mounted || time == null) return;
      setState(() => fields[k] =
          DateTime(day.year, day.month, day.day, time.hour, time.minute)
              .toUtc()
              .toIso8601String());
    } else {
      setState(() => fields[k] = day.toIso8601String().substring(0, 10));
    }
  }

  Widget field(String k) {
    final name = const {
          'organization_id': 'Client',
          'project_id': 'Linked project',
          'progress': 'Progress (%)',
          'follow_up_at': 'Follow-up · local time',
          'expires_at': 'Expires · local time',
          'first_time_transaction': 'New customers only',
          'duration_months': 'Duration in months',
          'staff_note': 'Internal note'
        }[k] ??
        label(k);
    final v = fields[k]!;
    if (k == 'scopes') {
      return OutlinedButton(
          onPressed: () async {
            final draft = {...scopes};
            String query = '';
            final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => StatefulBuilder(builder: (ctx, update) {
                      final list = task.choices[k]!
                          .where((p) => p['name']
                              .toString()
                              .toLowerCase()
                              .contains(query))
                          .toList();
                      return AlertDialog(
                          title: const Text('Eligible packages'),
                          content: SizedBox(
                              width: 530,
                              height: 450,
                              child: Column(children: [
                                TextField(
                                    decoration: const InputDecoration(
                                        hintText: 'Find package'),
                                    onChanged: (s) =>
                                        update(() => query = s.toLowerCase())),
                                Expanded(
                                    child: ListView.builder(
                                        itemCount: list.length,
                                        itemBuilder: (_, i) => CheckboxListTile(
                                            value:
                                                draft.contains(list[i]['id']),
                                            title: Text(list[i]['name']),
                                            onChanged: (yes) => update(() {
                                                  if (yes == true) {
                                                    draft.add(list[i]['id']);
                                                  } else {
                                                    draft.remove(list[i]['id']);
                                                  }
                                                }))))
                              ])),
                          actions: [
                            TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel')),
                            FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Apply'))
                          ]);
                    }));
            if (mounted && ok == true) {
              setState(() {
                scopes
                  ..clear()
                  ..addAll(draft);
              });
            }
          },
          child: Text(scopes.isEmpty
              ? 'All packages · select scope'
              : '${scopes.length} packages selected'));
    }
    if (k == 'first_time_transaction') {
      return SwitchListTile(
          title: Text(name),
          value: v == 'on',
          onChanged: (yes) => setState(() => fields[k] = yes ? 'on' : ''));
    }
    if (k.endsWith('_date') || k.endsWith('_at') || k.startsWith('period_')) {
      return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_month_outlined),
          title: Text(name),
          subtitle: Text(v.isEmpty ? 'Not set' : display(v)),
          onTap: () => date(k),
          trailing: v.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Clear',
                  onPressed: () => setState(() => fields[k] = ''),
                  icon: const Icon(Icons.clear)));
    }
    if (task.choices.containsKey(k)) {
      final org = fields['organization_id'] ?? task.initial['organization_id'];
      final opts = task.choices[k]!
          .where((o) => k != 'project_id' || o['organization_id'] == org);
      return DropdownButtonFormField<String>(
          key: ValueKey(k + v),
          initialValue: opts.any((o) => o['id'] == v) ? v : null,
          isExpanded: true,
          decoration: InputDecoration(labelText: name),
          items: [
            if (k == 'project_id')
              const DropdownMenuItem(value: '', child: Text('No project')),
            for (final o in opts)
              DropdownMenuItem<String>(
                  value: o['id'],
                  child: Text(o['name'], overflow: TextOverflow.ellipsis))
          ],
          onChanged: (s) => setState(() {
                fields[k] = s ?? '';
                if (k == 'organization_id' &&
                    fields.containsKey('project_id')) {
                  fields['project_id'] = '';
                }
              }));
    }
    final lines =
        ['achievements', 'next_steps', 'risks', 'decisions_needed'].contains(k);
    final multi = lines ||
        [
          'message',
          'summary',
          'update_summary',
          'staff_note',
          'internal_notes',
          'description'
        ].contains(k);
    return TextFormField(
        key: ValueKey(k),
        initialValue: v,
        keyboardType: k == 'recipient_email'
            ? TextInputType.emailAddress
            : multi
                ? TextInputType.multiline
                : const [
                    'progress',
                    'quoted_amount',
                    'discount_value',
                    'duration_months',
                    'max_redemptions',
                    'sort_order'
                  ].contains(k)
                    ? const TextInputType.numberWithOptions(decimal: true)
                    : TextInputType.text,
        minLines: multi ? 3 : 1,
        maxLines: multi ? 10 : 1,
        decoration: InputDecoration(
            labelText: name, helperText: lines ? 'One item per line' : null),
        onChanged: (s) => fields[k] = s);
  }

  @override
  Widget build(BuildContext context) => PopScope(
      canPop: !saving,
      child: Scaffold(
          appBar: AppBar(title: Text(task.title)),
          body: SafeArea(
              child: Center(
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 640),
                      child: AbsorbPointer(
                          absorbing: saving,
                          child: ListView(
                              padding: const EdgeInsets.all(20),
                              children: [
                                if (task.initial.isNotEmpty)
                                  Text(titleOf(task.initial),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge),
                                if (task.warning != null)
                                  Padding(
                                      padding: const EdgeInsets.only(top: 12),
                                      child: Text(task.warning!)),
                                for (final k in task.fields)
                                  if (k != 'duration_months' ||
                                      fields['duration'] == 'repeating')
                                    Padding(
                                        key: ValueKey(k),
                                        padding: const EdgeInsets.only(top: 18),
                                        child: field(k)),
                                if (error.isNotEmpty)
                                  Text(error,
                                      style: TextStyle(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .error)),
                                const SizedBox(height: 20),
                                FilledButton(
                                    onPressed: saving ? null : save,
                                    child:
                                        Text(saving ? 'Saving…' : task.title))
                              ])))))));
}
