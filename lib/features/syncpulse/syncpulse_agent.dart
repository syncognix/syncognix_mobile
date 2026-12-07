import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../core/services/app_services.dart';
import '../../core/theme/syncognix_theme.dart';
import '../../core/widgets/right_side_drawer.dart';
import '../../core/widgets/syncognix_motion.dart';
import '../services/data/services_repository.dart';
import '../services/models/service_models.dart';

/// SyncPulse AI Agent Emblem — inspired by Syncognix's official S brand mark,
/// fused with a living emerald pulse ring & waveform beacon.
class SyncPulseLogo extends StatefulWidget {
  final double size;
  final bool animate;

  const SyncPulseLogo({
    super.key,
    this.size = 38,
    this.animate = true,
  });

  @override
  State<SyncPulseLogo> createState() => _SyncPulseLogoState();
}

class _SyncPulseLogoState extends State<SyncPulseLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    if (widget.animate) {
      _pulseCtrl.repeat();
    }
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;

    return SizedBox(
      width: s,
      height: s,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          if (widget.animate)
            AnimatedBuilder(
              animation: _pulseCtrl,
              builder: (_, __) {
                final t = _pulseCtrl.value;
                final ringScale = 0.92 + t * 0.42;
                final ringAlpha = (1.0 - t).clamp(0.0, 1.0) * 0.48;
                return Transform.scale(
                  scale: ringScale,
                  child: Container(
                    width: s,
                    height: s,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: SyncognixColors.mint.withValues(alpha: ringAlpha),
                        width: 1.5,
                      ),
                    ),
                  ),
                );
              },
            ),
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF3F7664),
                  Color(0xFF10251F),
                ],
              ),
              border: Border.all(
                color: SyncognixColors.mint.withValues(alpha: 0.65),
                width: 1.1,
              ),
              boxShadow: [
                BoxShadow(
                  color: SyncognixColors.primaryGreen.withValues(alpha: 0.34),
                  blurRadius: 12,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Subtle diagonal pulse arc behind Syncognix S mark
                CustomPaint(
                  size: Size(s, s),
                  painter: _PulseArcPainter(),
                ),
                Padding(
                  padding: EdgeInsets.all(s * 0.24),
                  child: SvgPicture.asset(
                    'assets/brand/s_mark_white.svg',
                    fit: BoxFit.contain,
                  ),
                ),
              ],
            ),
          ),
          // Live AI pulse indicator dot
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: math.max(9, s * 0.24),
              height: math.max(9, s * 0.24),
              decoration: BoxDecoration(
                color: const Color(0xFFC0FBE4),
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFF10251F), width: 1.5),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFF99D2BD).withValues(alpha: 0.35);

    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width * 0.40,
    );
    canvas.drawArc(rect, -math.pi * 0.78, math.pi * 0.55, false, paint);
    canvas.drawArc(rect, math.pi * 0.22, math.pi * 0.45, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Floating Liquid-Glass SyncPulse AI Support Button.
/// Floats above the bottom-right edge and opens the SyncPulse AI concierge from the Right Side.
class SyncPulseFloatingButton extends ConsumerWidget {
  const SyncPulseFloatingButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = SyncognixColors.isDark(context);

    return Tooltip(
      message: 'Ask SyncPulse AI',
      child: Semantics(
        button: true,
        label: 'SyncPulse AI Support',
        child: SpringTapScale(
          pressedScale: 0.94,
          onTap: () {
            HapticFeedback.mediumImpact();
            showSyncPulseDrawer(context, ref);
          },
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.42 : 0.14),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: SyncognixColors.primaryGreen.withValues(alpha: 0.22),
                  blurRadius: 16,
                  spreadRadius: -3,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(6, 5, 13, 5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              const Color(0xFF1A2D26).withValues(alpha: 0.78),
                              const Color(0xFF0C1713).withValues(alpha: 0.72),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.84),
                              const Color(0xFFE6F3EE).withValues(alpha: 0.78),
                            ],
                    ),
                    border: Border.all(
                      color: isDark
                          ? SyncognixColors.mint.withValues(alpha: 0.36)
                          : SyncognixColors.brandTo.withValues(alpha: 0.30),
                      width: 1.1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SyncPulseLogo(size: 34),
                      const SizedBox(width: 8),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SyncPulse',
                            style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : SyncognixColors.lightInk,
                              fontWeight: FontWeight.w800,
                              fontSize: 12.5,
                              letterSpacing: -0.2,
                              height: 1.05,
                            ),
                          ),
                          Text(
                            'AI Support',
                            style: TextStyle(
                              color: isDark
                                  ? SyncognixColors.mint
                                  : SyncognixColors.brandTo,
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                              height: 1.15,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the SyncPulse AI Concierge & Support Agent sliding in from the RIGHT side.
Future<void> showSyncPulseDrawer(
  BuildContext context,
  WidgetRef ref, {
  String? initialPrompt,
}) {
  return showRightSideDrawer<void>(
    context: context,
    title: 'SyncPulse AI',
    subtitle: 'Instant scope matching & 24/7 studio support',
    leading: const SyncPulseLogo(size: 34, animate: false),
    builder: (drawerCtx) => _SyncPulseConversation(
      parentContext: context,
      drawerContext: drawerCtx,
      initialPrompt: initialPrompt,
    ),
  );
}

class _PulseMessage {
  final bool fromUser;
  final String text;
  final List<ServiceItem> matches;
  final String? quickRoute;
  final String? quickRouteLabel;

  const _PulseMessage({
    required this.fromUser,
    required this.text,
    this.matches = const [],
    this.quickRoute,
    this.quickRouteLabel,
  });
}

class _SyncPulseConversation extends ConsumerStatefulWidget {
  final BuildContext parentContext;
  final BuildContext drawerContext;
  final String? initialPrompt;

  const _SyncPulseConversation({
    required this.parentContext,
    required this.drawerContext,
    this.initialPrompt,
  });

  @override
  ConsumerState<_SyncPulseConversation> createState() =>
      _SyncPulseConversationState();
}

class _SyncPulseConversationState
    extends ConsumerState<_SyncPulseConversation> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_PulseMessage> _messages = [
    const _PulseMessage(
      fromUser: false,
      text:
          'Hi! I’m SyncPulse, your Syncognix AI strategist. Tell me what you want to launch, automate, or fix—and I’ll match you to fixed-scope packages or route you to our senior team.',
    ),
  ];

  static const _starterPrompts = [
    'Shopify + AI workflow',
    'Launch a mobile app',
    'Brand & website under \$2k',
    'Cloud & DevOps',
    'Monthly retainer plans',
    'Talk to human support',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialPrompt != null &&
        widget.initialPrompt!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _sendPrompt(widget.initialPrompt!);
      });
    }
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _navigateFromDrawer(String route) {
    Navigator.of(widget.drawerContext).pop();
    if (!widget.parentContext.mounted) return;
    if (route == '/' ||
        route == '/services' ||
        route == '/projects' ||
        route == '/support' ||
        route == '/account') {
      widget.parentContext.go(route);
    } else {
      widget.parentContext.push(route);
    }
  }

  Future<void> _sendPrompt(String raw) async {
    final text = raw.trim();
    if (text.isEmpty) return;
    _inputCtrl.clear();

    final catalog = ref.read(servicesCatalogProvider).valueOrNull;
    final localReply = _buildReply(text, catalog);

    // Show user message immediately and try live SyncPulse LLM on syncognix.com;
    // fall back instantaneously to our grounded local matcher if offline.
    final history = _messages
        .where((m) => m.text.isNotEmpty)
        .take(6)
        .map((m) => {
              'role': m.fromUser ? 'user' : 'assistant',
              'content': m.text,
            })
        .toList();

    setState(() {
      _messages.add(_PulseMessage(fromUser: true, text: text));
    });
    _scrollToBottom();

    _PulseMessage finalReply = localReply;
    try {
      final live = await AppServices.instance.api.askSyncPulse(
        message: text,
        history: history,
      );
      final answer = live['answer']?.toString().trim() ?? '';
      if (answer.isNotEmpty) {
        final rawActions = live['actions'];
        String? route = localReply.quickRoute;
        String? routeLabel = localReply.quickRouteLabel;
        if (rawActions is List && rawActions.isNotEmpty) {
          final first = rawActions.first;
          if (first is Map) {
            final href = first['href']?.toString() ?? '';
            final label = first['label']?.toString() ?? '';
            if (href.startsWith('/') && label.isNotEmpty) {
              route = href;
              routeLabel = label;
            }
          }
        }
        finalReply = _PulseMessage(
          fromUser: false,
          text: answer,
          matches: localReply.matches,
          quickRoute: route,
          quickRouteLabel: routeLabel,
        );
      }
    } catch (_) {
      // Offline or unreachable: use grounded local Syncognix catalog matcher.
    }

    if (!mounted) return;
    setState(() {
      _messages.add(finalReply);
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent + 160,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  _PulseMessage _buildReply(String query, ServicesCatalog? catalog) {
    final q = query.toLowerCase();

    // Direct intent handlers
    if (q.contains('human') ||
        q.contains('support') ||
        q.contains('ticket') ||
        q.contains('agent') && q.contains('talk')) {
      return const _PulseMessage(
        fromUser: false,
        text:
            'Our human studio team responds within one business day—and portal clients get 24/7 ticket routing. Tap below to open Support or message us directly.',
        quickRoute: '/contact',
        quickRouteLabel: 'Contact Human Support',
      );
    }

    if (q.contains('retainer') ||
        q.contains('monthly') ||
        q.contains('engagement plan') ||
        q.contains('plans')) {
      return const _PulseMessage(
        fromUser: false,
        text:
            'We offer three clear partnership paths—Launch (\$2,950 one-time), Growth (\$1,950/mo blended senior capacity), and Continuity (\$850/mo managed support)—all backed by Google Play Billing.',
        quickRoute: '/plans',
        quickRouteLabel: 'Compare Engagement Plans',
      );
    }

    if (q.contains('billing') ||
        q.contains('google play') ||
        q.contains('payment') ||
        q.contains('refund')) {
      return const _PulseMessage(
        fromUser: false,
        text:
            'All in-app packages and retainers use native Google Play Billing for instant confirmation and subscription management. You can also submit a custom Project Brief before purchasing.',
        quickRoute: '/start',
        quickRouteLabel: 'Start Custom Project Brief',
      );
    }

    if (catalog == null || catalog.services.isEmpty) {
      return const _PulseMessage(
        fromUser: false,
        text:
            'I can scope that directly with our delivery leads. Start our 5-step guided brief and you’ll get a written scope within one business day.',
        quickRoute: '/start',
        quickRouteLabel: 'Start Guided Brief',
      );
    }

    // Extract optional budget ceiling (e.g. "under $2k", "under 1000")
    int? maxBudget;
    final kMatch = RegExp(r'under\s*\$?(\d+)\s*k').firstMatch(q);
    final numMatch = RegExp(r'under\s*\$?(\d{3,5})').firstMatch(q);
    if (kMatch != null) {
      maxBudget = int.tryParse(kMatch.group(1)!)! * 1000;
    } else if (numMatch != null) {
      maxBudget = int.tryParse(numMatch.group(1)!);
    }

    // Synonym expansion for intelligent local semantic matching
    final synonyms = <String, List<String>>{
      'shopify': ['shopify', 'ecommerce', 'store', 'woocommerce', 'web'],
      'ai': ['ai', 'automation', 'agent', 'workflow', 'chatbot', 'llm'],
      'app': ['app', 'mobile', 'flutter', 'ios', 'android', 'web-app'],
      'website': ['website', 'web', 'landing', 'webflow', 'wordpress', 'next'],
      'brand': ['brand', 'branding', 'logo', 'creative', 'identity', 'design'],
      'cloud': ['cloud', 'aws', 'devops', 'docker', 'kubernetes', 'server'],
      'seo': ['seo', 'marketing', 'growth', 'ads', 'social', 'gmb'],
      'crm': ['crm', 'hubspot', 'salesforce', 'zapier', 'workflow'],
      'security': ['security', 'cybersecurity', 'compliance', 'audit'],
    };

    final tokens = q
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 2)
        .toSet();

    final expanded = <String>{...tokens};
    for (final t in tokens) {
      for (final entry in synonyms.entries) {
        if (t == entry.key || entry.value.contains(t)) {
          expanded.addAll(entry.value);
        }
      }
    }

    final scored = <(ServiceItem, int)>[];
    for (final s in catalog.services) {
      if (maxBudget != null &&
          s.startingPrice > 0 &&
          s.startingPrice > maxBudget) {
        continue;
      }
      var score = 0;
      final hayTitle = s.title.toLowerCase();
      final hayDesc = s.description.toLowerCase();
      final hayCat = s.categorySlug.toLowerCase();

      for (final word in expanded) {
        if (hayTitle.contains(word)) score += 5;
        if (hayCat.contains(word)) score += 3;
        if (hayDesc.contains(word)) score += 2;
      }
      if (score > 0) {
        scored.add((s, score));
      }
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    final top = scored.take(3).map((e) => e.$1).toList();

    if (top.isNotEmpty) {
      final budgetNote =
          maxBudget != null ? ' under \$$maxBudget' : '';
      return _PulseMessage(
        fromUser: false,
        text:
            'Here are the strongest Syncognix Pro packages matching your goal$budgetNote. Tap any card to inspect tiers and deliverables, or launch a custom brief:',
        matches: top,
        quickRoute: '/start',
        quickRouteLabel: 'Customize in Project Brief',
      );
    }

    return const _PulseMessage(
      fromUser: false,
      text:
          'That sounds like a tailored cross-discipline build. Tell our senior leads the timeline and goals in a quick 5-step brief—we’ll return a fixed written scope within one business day.',
      quickRoute: '/start',
      quickRouteLabel: 'Start Guided Brief',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            itemCount: _messages.length,
            itemBuilder: (context, i) => _buildBubble(context, _messages[i], isDark),
          ),
        ),

        // Sleek horizontal quick-prompt suggestion strip right above the composer
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            itemCount: _starterPrompts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final p = _starterPrompts[i];
              return InkWell(
                onTap: () {
                  HapticFeedback.selectionClick();
                  _sendPrompt(p);
                },
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: SyncognixColors.surfaceSoftBg(context),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: SyncognixColors.brandAccent(context)
                          .withValues(alpha: 0.34),
                    ),
                  ),
                  child: Text(
                    p,
                    style: TextStyle(
                      color: SyncognixColors.textPrimary(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        // Bottom Prompt Composer
        Container(
          padding: EdgeInsets.fromLTRB(
            14,
            10,
            14,
            MediaQuery.viewInsetsOf(context).bottom + 14,
          ),
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF101916)
                : SyncognixColors.lightSurfaceSoft,
            border: Border(
              top: BorderSide(color: SyncognixColors.border(context)),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _inputCtrl,
                  textInputAction: TextInputAction.send,
                  onSubmitted: _sendPrompt,
                  decoration: InputDecoration(
                    hintText: 'Ask SyncPulse AI anything...',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(
                        color: SyncognixColors.border(context),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(
                        color: SyncognixColors.brandAccent(context),
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 44,
                height: 44,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: const CircleBorder(),
                    backgroundColor: SyncognixColors.brandAccent(context),
                    foregroundColor: SyncognixColors.onBrand(context),
                  ),
                  onPressed: () => _sendPrompt(_inputCtrl.text),
                  child: const Icon(Icons.arrow_upward_rounded, size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBubble(BuildContext context, _PulseMessage msg, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment:
            msg.fromUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            constraints: const BoxConstraints(maxWidth: 310),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            decoration: BoxDecoration(
              color: msg.fromUser
                  ? SyncognixColors.brandAccent(context)
                  : (isDark
                      ? const Color(0xFF17221E)
                      : SyncognixColors.lightSurfaceSoft),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(18),
                topRight: const Radius.circular(18),
                bottomLeft: Radius.circular(msg.fromUser ? 18 : 4),
                bottomRight: Radius.circular(msg.fromUser ? 4 : 18),
              ),
              border: msg.fromUser
                  ? null
                  : Border.all(color: SyncognixColors.border(context)),
            ),
            child: Text(
              msg.text,
              style: TextStyle(
                color: msg.fromUser
                    ? SyncognixColors.onBrand(context)
                    : SyncognixColors.textPrimary(context),
                fontSize: 13.5,
                height: 1.45,
              ),
            ),
          ),

          // Matched Service Cards
          if (msg.matches.isNotEmpty) ...[
            const SizedBox(height: 8),
            ...msg.matches.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () =>
                      _navigateFromDrawer('/services/${s.categorySlug}/${s.slug}'),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: SyncognixColors.cardBg(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: SyncognixColors.brandAccent(context)
                            .withValues(alpha: 0.38),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: SyncognixColors.textPrimary(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.formattedStartingPrice,
                                style: TextStyle(
                                  color: SyncognixColors.brandAccent(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: SyncognixColors.brandAccent(context),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],

          // Quick Action Button
          if (msg.quickRoute != null && msg.quickRouteLabel != null) ...[
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () => _navigateFromDrawer(msg.quickRoute!),
              icon: const Icon(Icons.bolt_rounded, size: 16),
              label: Text(msg.quickRouteLabel!),
              style: OutlinedButton.styleFrom(
                foregroundColor: SyncognixColors.brandAccent(context),
                side: BorderSide(
                  color: SyncognixColors.brandAccent(context)
                      .withValues(alpha: 0.50),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(999),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                textStyle: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
