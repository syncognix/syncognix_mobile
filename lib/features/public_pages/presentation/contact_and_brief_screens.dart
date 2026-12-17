import 'package:flutter/material.dart';
import '../../../core/config/app_config.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _submitting = false;
  bool _submitted = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_submitting || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    try {
      await AppServices.instance.api.postJson(
        '/contact',
        {
          'name': _nameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
          'subject': _subjectCtrl.text.trim(),
          'message': _messageCtrl.text.trim(),
        },
        auth: false,
      );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitted = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppServices.friendlyErrorMessage(
              e,
              fallback: 'Could not send message. Please try again.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Syncognix')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const SyncognixBadge(label: 'Get in touch'),
          const SizedBox(height: 12),
          Text('Tell us what you need.',
              style: Theme.of(context)
                  .textTheme
                  .headlineLarge
                  ?.copyWith(fontSize: 27)),
          const SizedBox(height: 8),
          Text(
            'Required fields are marked *. We reply within one business day.',
            style: TextStyle(
                color: SyncognixColors.textSecondary(context), fontSize: 14),
          ),
          const SizedBox(height: 18),
          if (_submitted)
            SyncognixCard(
              highlighted: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.check_circle_rounded,
                      color: SyncognixColors.brandAccent(context), size: 32),
                  const SizedBox(height: 10),
                  Text('Message received',
                      style: TextStyle(
                          color: SyncognixColors.textPrimary(context),
                          fontSize: 18,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(
                      'Our team will respond to your email within one business day.',
                      style: TextStyle(
                          color: SyncognixColors.textSecondary(context))),
                  const SizedBox(height: 14),
                  SyncognixOutlineButton(
                    label: 'Send another message',
                    onPressed: () {
                      _nameCtrl.clear();
                      _emailCtrl.clear();
                      _phoneCtrl.clear();
                      _subjectCtrl.clear();
                      _messageCtrl.clear();
                      setState(() => _submitted = false);
                    },
                  ),
                ],
              ),
            )
          else
            SyncognixCard(
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      autofillHints: const [AutofillHints.name],
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                          labelText: 'Name *', hintText: 'Jane Smith'),
                      validator: (v) => (v == null || v.trim().length < 2)
                          ? 'Please enter your name (min 2 characters)'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _emailCtrl,
                      autofillHints: const [AutofillHints.email],
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                          labelText: 'Email address *',
                          hintText: 'jane@company.com'),
                      validator: (v) =>
                          (v == null || !AppServices.isValidEmail(v))
                              ? 'Please enter a valid email address'
                              : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phoneCtrl,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      textInputAction: TextInputAction.next,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                          labelText: 'Phone (optional)',
                          hintText: '+1 (555) 000-0000'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _subjectCtrl,
                      decoration: const InputDecoration(
                          labelText: 'Subject (optional)',
                          hintText: 'How can we help?'),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _messageCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Message *',
                        hintText:
                            'Tell us about your project, goals, and timeline.',
                      ),
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Please enter at least 10 characters'
                          : null,
                    ),
                    const SizedBox(height: 18),
                    SyncognixPrimaryButton(
                      label: 'Send Message',
                      icon: Icons.send_rounded,
                      loading: _submitting,
                      fullWidth: true,
                      onPressed: _submit,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 22),
          const SectionHeader(eyebrow: 'Departments', title: 'Direct channels'),
          const SizedBox(height: 12),
          const _DeptTile('Projects & partnerships', AppConfig.contactEmail,
              'mailto:${AppConfig.contactEmail}', Icons.handshake_outlined),
          const _DeptTile('Client support', AppConfig.supportEmail,
              'mailto:${AppConfig.supportEmail}', Icons.support_agent_outlined),
          const _DeptTile('Help desk', AppConfig.helpEmail,
              'mailto:${AppConfig.helpEmail}', Icons.build_circle_outlined),
          const _DeptTile('Call Syncognix', AppConfig.phoneNumber,
              'tel:${AppConfig.phoneDial}', Icons.phone_outlined),
        ],
      ),
    );
  }
}

class _DeptTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final String url;
  final IconData icon;
  const _DeptTile(this.title, this.subtitle, this.url, this.icon);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SyncognixCard(
        onTap: () => AppServices.instance.openExternalUrl(url),
        child: Row(
          children: [
            Icon(icon, color: SyncognixColors.brandAccent(context)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          color: SyncognixColors.textPrimary(context),
                          fontWeight: FontWeight.w600)),
                  Text(subtitle,
                      style: TextStyle(
                          color: SyncognixColors.accentLabel(context),
                          fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.open_in_new_rounded,
                size: 16, color: SyncognixColors.textSecondary(context)),
          ],
        ),
      ),
    );
  }
}

/// 5-Step Guided Project Brief matching https://syncognix.com/start
class ScopeSelection {
  final String key;
  final String title;
  final String price;
  final String guidance;
  const ScopeSelection(this.key, this.title, this.price, {this.guidance = ''});
}

class ProjectBriefScreen extends StatefulWidget {
  final ScopeSelection? selection;
  const ProjectBriefScreen({super.key, this.selection});

  @override
  State<ProjectBriefScreen> createState() => _ProjectBriefScreenState();
}

class _ProjectBriefScreenState extends State<ProjectBriefScreen> {
  int _step = 0;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController(text: '+1 ');
  final _companyCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _outcomeCtrl = TextEditingController();
  final _detailCtrl = TextEditingController();

  String? _direction;
  String? _stage;
  String? _timeline;
  String? _budget;
  bool _submitting = false;
  bool _submitted = false;

  static const _directions = [
    'Web & App Development',
    'Software & Product Engineering',
    'AI & Automation',
    'Cloud & DevOps',
    'Hosting & Domains',
    'Cybersecurity & Compliance',
    'Digital Marketing & Growth',
    'CRM & Business Platforms',
    'Branding & Creative',
    'Managed IT & Support',
    'Virtual Assistants & Support',
  ];

  static const _stages = [
    'Starting from scratch',
    'Replacing or redesigning existing',
    'Scaling an active product/operation',
    'Need a strategy audit first',
  ];

  static const _timelines = [
    'As soon as possible (1–2 weeks)',
    'Within 30 days',
    'Within 1–3 months',
    'Flexible / exploring options',
  ];

  static const _budgets = [
    'Under \$1,500',
    '\$1,500 – \$5,000',
    '\$5,000 – \$15,000',
    '\$15,000+',
    'Monthly retainer (\$850 – \$2,500+/mo)',
  ];

  int get _readinessPercent {
    var score = 0;
    if (_nameCtrl.text.trim().isNotEmpty && _emailCtrl.text.contains('@')) {
      score += 25;
    }
    if (_direction != null) score += 20;
    if (_stage != null) score += 15;
    if (_timeline != null) score += 20;
    if (_budget != null) score += 20;
    return score;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _companyCtrl.dispose();
    _websiteCtrl.dispose();
    _outcomeCtrl.dispose();
    _detailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitBrief() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      await AppServices.instance.api.postJson(
        '/brief',
        {
          'name': _nameCtrl.text.trim(),
          'email': _emailCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
          'company': _companyCtrl.text.trim(),
          'company_website': _websiteCtrl.text.trim(),
          'direction': _direction,
          'stage': _stage,
          'outcome': _outcomeCtrl.text.trim(),
          'project_detail': _detailCtrl.text.trim(),
          if (widget.selection case final selection?)
            'package_key': selection.key,
          'timeline': _timeline,
          'budget': _budget,
        },
        auth: AppServices.instance.api.isAuthenticated,
      );
      if (!mounted) return;
      setState(() {
        _submitting = false;
        _submitted = true;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppServices.friendlyErrorMessage(
              e,
              fallback: 'Could not submit project brief. Please try again.',
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
        canPop: _submitted || _step == 0,
        onPopInvokedWithResult: (popped, _) {
          if (!popped && !_submitted && _step > 0) _goBack();
        },
        child: Scaffold(
          appBar: AppBar(title: const Text('Start a Project')),
          body: ResponsiveContent(
              child: _submitted
                  ? Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: SyncognixCard(
                          highlighted: true,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle_rounded,
                                  color: SyncognixColors.brandAccent(context),
                                  size: 48),
                              const SizedBox(height: 14),
                              Text('Project Brief Submitted',
                                  style: TextStyle(
                                      color:
                                          SyncognixColors.textPrimary(context),
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700)),
                              const SizedBox(height: 8),
                              Text(
                                'Our senior team will review your brief and respond with a tailored package recommendation within one business day.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                    color:
                                        SyncognixColors.textSecondary(context)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : ListView(
                      key: ValueKey(_step),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                      children: [
                        Row(
                          children: [
                            SyncognixBadge(label: 'Step ${_step + 1} of 5'),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Brief readiness $_readinessPercent%',
                                textAlign: TextAlign.end,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: SyncognixColors.brandAccent(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: _readinessPercent / 100,
                            minHeight: 6,
                            backgroundColor:
                                SyncognixColors.surfaceSoftBg(context),
                            color: SyncognixColors.brandAccent(context),
                          ),
                        ),
                        const SizedBox(height: 20),
                        if (widget.selection case final selection?) ...[
                          SyncognixCard(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(selection.title,
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              const SizedBox(height: 4),
                              Text(selection.price),
                              if (selection.guidance.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(selection.guidance),
                              ],
                              const SizedBox(height: 8),
                              const Text(
                                  'This request carries no charge and starts no subscription.'),
                            ],
                          )),
                          const SizedBox(height: 18),
                        ],
                        _buildStepContent(),
                        const SizedBox(height: 22),
                        SyncognixPrimaryButton(
                          label:
                              _step == 4 ? 'Submit Project Brief' : 'Continue',
                          loading: _submitting,
                          onPressed: _handleNext,
                        ),
                        if (_step > 0) ...[
                          const SizedBox(height: 8),
                          TextButton(
                              onPressed: _submitting ? null : _goBack,
                              child: const Text('Back')),
                        ],
                      ],
                    )),
        ));
  }

  void _goBack() {
    if (_submitting || _step == 0) return;
    FocusScope.of(context).unfocus();
    setState(() => _step--);
  }

  void _handleNext() {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    if (_step == 0) {
      if (_nameCtrl.text.trim().length < 2 ||
          !AppServices.isValidEmail(_emailCtrl.text)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Please enter your name and a valid work email.')),
        );
        return;
      }
    }
    if (_step < 4) {
      setState(() => _step++);
    } else {
      _submitBrief();
    }
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return SyncognixCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('First, where can our team reach you?',
                  style: TextStyle(
                      color: SyncognixColors.textPrimary(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              TextField(
                  controller: _nameCtrl,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                      labelText: 'Your name *', hintText: 'Jane Smith')),
              const SizedBox(height: 12),
              TextField(
                  controller: _emailCtrl,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => setState(() {}),
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                      labelText: 'Work email *', hintText: 'jane@company.com')),
              const SizedBox(height: 12),
              TextField(
                  controller: _phoneCtrl,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                      labelText: 'Phone number (optional)')),
              const SizedBox(height: 12),
              TextField(
                  controller: _companyCtrl,
                  autofillHints: const [AutofillHints.organizationName],
                  textInputAction: TextInputAction.next,
                  decoration:
                      const InputDecoration(labelText: 'Company (optional)')),
              const SizedBox(height: 12),
              TextField(
                  controller: _websiteCtrl,
                  decoration: const InputDecoration(
                      labelText: 'Company website (optional)',
                      hintText: 'company.com')),
            ],
          ),
        );
      case 1:
        return SyncognixCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('What discipline best fits your goal?',
                  style: TextStyle(
                      color: SyncognixColors.textPrimary(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _directions
                    .map(
                      (d) => ChoiceChip(
                        label: Text(d),
                        selected: _direction == d,
                        selectedColor: SyncognixColors.brandAccent(context),
                        backgroundColor: SyncognixColors.surfaceSoftBg(context),
                        side: BorderSide(
                            color: _direction == d
                                ? SyncognixColors.brandAccent(context)
                                : SyncognixColors.border(context)),
                        labelStyle: TextStyle(
                          color: _direction == d
                              ? SyncognixColors.onBrand(context)
                              : SyncognixColors.chipText(context),
                          fontWeight: FontWeight.w600,
                        ),
                        onSelected: (_) => setState(() => _direction = d),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        );
      case 2:
        return SyncognixCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Where are you right now?',
                  style: TextStyle(
                      color: SyncognixColors.textPrimary(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              RadioGroup<String>(
                groupValue: _stage,
                onChanged: (v) => setState(() => _stage = v),
                child: Column(
                  children: _stages
                      .map(
                        (s) => RadioListTile<String>(
                          value: s,
                          activeColor: SyncognixColors.brandAccent(context),
                          title: Text(s,
                              style: TextStyle(
                                  color: SyncognixColors.textPrimary(context),
                                  fontSize: 14)),
                        ),
                      )
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _outcomeCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Desired outcome',
                  hintText: 'What should be true 90 days after launch?',
                ),
              ),
            ],
          ),
        );
      case 3:
        return SyncognixCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Timeline & Investment Range',
                  style: TextStyle(
                      color: SyncognixColors.textPrimary(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Text('Target timeline',
                  style: TextStyle(
                      color: SyncognixColors.accentLabel(context),
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _timelines
                    .map((t) => ChoiceChip(
                          label: Text(t),
                          selected: _timeline == t,
                          selectedColor: SyncognixColors.brandAccent(context),
                          backgroundColor:
                              SyncognixColors.surfaceSoftBg(context),
                          side: BorderSide(
                              color: _timeline == t
                                  ? SyncognixColors.brandAccent(context)
                                  : SyncognixColors.border(context)),
                          labelStyle: TextStyle(
                              color: _timeline == t
                                  ? SyncognixColors.onBrand(context)
                                  : SyncognixColors.chipText(context),
                              fontSize: 12.5),
                          onSelected: (_) => setState(() => _timeline = t),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 18),
              Text('Estimated investment',
                  style: TextStyle(
                      color: SyncognixColors.accentLabel(context),
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _budgets
                    .map((b) => ChoiceChip(
                          label: Text(b),
                          selected: _budget == b,
                          selectedColor: SyncognixColors.brandAccent(context),
                          backgroundColor:
                              SyncognixColors.surfaceSoftBg(context),
                          side: BorderSide(
                              color: _budget == b
                                  ? SyncognixColors.brandAccent(context)
                                  : SyncognixColors.border(context)),
                          labelStyle: TextStyle(
                              color: _budget == b
                                  ? SyncognixColors.onBrand(context)
                                  : SyncognixColors.chipText(context),
                              fontSize: 12.5),
                          onSelected: (_) => setState(() => _budget = b),
                        ))
                    .toList(),
              ),
            ],
          ),
        );
      default:
        return SyncognixCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Review your project brief',
                  style: TextStyle(
                      color: SyncognixColors.textPrimary(context),
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              _SummaryRow('Contact', '${_nameCtrl.text} (${_emailCtrl.text})'),
              _SummaryRow('Direction', _direction ?? 'Not set'),
              _SummaryRow('Stage', _stage ?? 'Not set'),
              _SummaryRow('Timeline', _timeline ?? 'Not set'),
              _SummaryRow('Investment', _budget ?? 'Not set'),
              const SizedBox(height: 12),
              TextField(
                controller: _detailCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Anything else we should know? (optional)',
                  hintText: 'Links, constraints, or current tools...',
                ),
              ),
            ],
          ),
        );
    }
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  const _SummaryRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(label,
                style: TextStyle(
                    color: SyncognixColors.textSecondary(context),
                    fontSize: 13)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(
                    color: SyncognixColors.textPrimary(context),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5)),
          ),
        ],
      ),
    );
  }
}
