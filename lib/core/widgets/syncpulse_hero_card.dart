import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../features/syncpulse/syncpulse_agent.dart';
import '../theme/syncognix_theme.dart';
import 'syncognix_motion.dart';

/// Hero Idea 3 — SyncPulse & Proof (Faithful Native Flutter Implementation)
/// - Architectural 24px sage-grid card (adapts cleanly to Light & Dark themes)
/// - Headline: "Your next move. Made real." (sage/mint highlighted)
/// - Tilted (-6deg) 3-column Kinetic Tech Stack Capsule Stage with opposing
///   natural vertical smooth infinite scrolling & soft top/bottom fade mask
/// - Integrated SyncPulse AI Prompt Box launching the Right-Side SyncPulse AI Drawer
class SyncPulseHeroCard extends StatelessWidget {
  final VoidCallback onLaunchSyncPulse;

  const SyncPulseHeroCard({
    super.key,
    required this.onLaunchSyncPulse,
  });

  static const _col1 = [
    _StackCapsule('Shopify', svg: 'shopify'),
    _StackCapsule('Next.js', svg: 'nextjs', accent: true),
    _StackCapsule('React', svg: 'react'),
    _StackCapsule('Webflow', svg: 'webflow'),
    _StackCapsule('WooCommerce', svg: 'woocommerce'),
    _StackCapsule('WordPress', svg: 'wordpress'),
    _StackCapsule('Google', svg: 'google'),
    _StackCapsule('Laravel', svg: 'laravel'),
    _StackCapsule('Figma', svg: 'figma'),
    _StackCapsule('Adobe', svg: 'adobe'),
  ];

  static const _col2 = [
    _StackCapsule('AWS', svg: 'aws', bright: true),
    _StackCapsule('Google Cloud', svg: 'google-cloud'),
    _StackCapsule('Azure', svg: 'azure'),
    _StackCapsule('Cloudflare', svg: 'cloudflare'),
    _StackCapsule('Docker', svg: 'docker'),
    _StackCapsule('Kubernetes', svg: 'kubernetes'),
    _StackCapsule('Vercel', svg: 'vercel', accent: true),
    _StackCapsule('GitHub', svg: 'github'),
    _StackCapsule('YouTube', svg: 'youtube'),
    _StackCapsule('AI Agents', icon: Icons.auto_awesome_rounded),
  ];

  static const _col3 = [
    _StackCapsule('Salesforce', svg: 'salesforce'),
    _StackCapsule('HubSpot', svg: 'hubspot'),
    _StackCapsule('Zapier', svg: 'zapier', accent: true),
    _StackCapsule('Slack', svg: 'slack'),
    _StackCapsule('Twilio', svg: 'twilio'),
    _StackCapsule('Zendesk', svg: 'zendesk'),
    _StackCapsule('Notion', svg: 'notion'),
    _StackCapsule('Meta Ads', svg: 'meta'),
    _StackCapsule('Google Ads', svg: 'google-ads'),
    _StackCapsule('Mailchimp', svg: 'mailchimp'),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);
    final isCompact = MediaQuery.sizeOf(context).width < 380;

    final cardBg = isDark ? const Color(0xFF111414) : const Color(0xFFFFFFFF);
    final cardBorder =
        isDark ? const Color(0xFF2B3531) : const Color(0xFFBFC9C3);
    final accentColor =
        isDark ? const Color(0xFF99D2BD) : const Color(0xFF3F7664);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: cardBorder),
          ),
          child: CustomPaint(
            painter: _ArchGridPainter(
              lineColor: const Color(0xFF3F7664)
                  .withValues(alpha: isDark ? 0.11 : 0.08),
            ),
            child: Padding(
              padding: EdgeInsets.all(isCompact ? 18 : 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Headline (Outfit Display Bold — matches Hero Idea 3 spec)
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Your next move. ',
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFE1E3E2)
                                : const Color(0xFF191C1C),
                          ),
                        ),
                        TextSpan(
                          text: 'Made real.',
                          style: TextStyle(color: accentColor),
                        ),
                      ],
                    ),
                    style: GoogleFonts.outfit(
                      fontSize: isCompact ? 28 : 31,
                      fontWeight: FontWeight.w700,
                      height: 1.13,
                      letterSpacing: -0.9,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Compare fixed-scope packages or ask SyncPulse AI to match your goal to the right plan.',
                    style: TextStyle(
                      color: isDark
                          ? const Color(0xFFBFC9C3)
                          : const Color(0xFF404945),
                      fontSize: 14,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 2. Kinetic Tech Stack Stage (-6deg tilted 3-column infinite vertical capsules)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      height: isCompact ? 236 : 256,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF0C0F0F),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0xFF404945)),
                      ),
                      child: ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.white,
                            Colors.white,
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.16, 0.84, 1.0],
                        ).createShader(bounds),
                        blendMode: BlendMode.dstIn,
                        child: Transform.rotate(
                          angle: -6 * math.pi / 180,
                          child: Transform.scale(
                            scale: 1.12,
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _VerticalCapsuleColumn(
                                      items: _col1,
                                      scrollUp: true,
                                      secondsPerCycle: 24,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: _VerticalCapsuleColumn(
                                      items: _col2,
                                      scrollUp: false,
                                      secondsPerCycle: 24,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: _VerticalCapsuleColumn(
                                      items: _col3,
                                      scrollUp: true,
                                      secondsPerCycle: 26,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 3. SyncPulse AI Prompt Box (exact Hero Idea 3 layout)
                  SpringTapScale(
                    onTap: onLaunchSyncPulse,
                    pressedScale: 0.982,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF191C1C),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFF404945)),
                      ),
                      child: Row(
                        children: [
                          const SyncPulseLogo(size: 38, animate: false),
                          const SizedBox(width: 11),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Ask SyncPulse AI',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Color(0xFFE1E3E2),
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                SizedBox(height: 1),
                                Text(
                                  '"Need a Shopify + AI workflow..."',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Color(0xFFBFC9C3),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF99D2BD),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'Ask',
                              style: TextStyle(
                                color: Color(0xFF00382A),
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StackCapsule {
  final String name;
  final String? svg;
  final IconData? icon;
  final bool accent;
  final bool bright;

  const _StackCapsule(
    this.name, {
    this.svg,
    this.icon,
    this.accent = false,
    this.bright = false,
  });
}

class _VerticalCapsuleColumn extends StatefulWidget {
  final List<_StackCapsule> items;
  final bool scrollUp;
  final int secondsPerCycle;

  const _VerticalCapsuleColumn({
    required this.items,
    required this.scrollUp,
    required this.secondsPerCycle,
  });

  @override
  State<_VerticalCapsuleColumn> createState() => _VerticalCapsuleColumnState();
}

class _VerticalCapsuleColumnState extends State<_VerticalCapsuleColumn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.secondsPerCycle),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const pillHeight = 36.0;
    const gap = 8.0;
    final setHeight = widget.items.length * (pillHeight + gap);

    Widget buildPill(_StackCapsule item) {
      final Color bg;
      final Color border;
      final Color fg;
      if (item.bright) {
        bg = const Color(0xFF99D2BD);
        border = const Color(0xFF99D2BD);
        fg = const Color(0xFF00382A);
      } else if (item.accent) {
        bg = const Color(0xFF3F7664);
        border = const Color(0xFF99D2BD);
        fg = const Color(0xFFC0FBE4);
      } else {
        bg = const Color(0xFF1D2020);
        border = const Color(0xFF404945);
        fg = const Color(0xFFE1E3E2);
      }

      return Container(
        height: pillHeight,
        margin: const EdgeInsets.only(bottom: gap),
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: border, width: 1.0),
        ),
        child: Row(
          children: [
            if (item.svg != null)
              Container(
                width: 19,
                height: 19,
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: item.bright ? 0.92 : 0.96),
                  shape: BoxShape.circle,
                ),
                child: SvgPicture.asset(
                  'assets/partners/${item.svg}.svg',
                  fit: BoxFit.contain,
                ),
              )
            else if (item.icon != null)
              Icon(item.icon, size: 15, color: const Color(0xFF99D2BD)),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final singleTrack = Column(
      mainAxisSize: MainAxisSize.min,
      children: widget.items.map(buildPill).toList(),
    );

    return ClipRect(
      child: OverflowBox(
        alignment: Alignment.topCenter,
        minHeight: 0,
        maxHeight: double.infinity,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final dy = widget.scrollUp
                ? -(_controller.value * setHeight)
                : -setHeight + (_controller.value * setHeight);
            return Transform.translate(
              offset: Offset(0, dy),
              child: child,
            );
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [singleTrack, singleTrack],
          ),
        ),
      ),
    );
  }
}

class _ArchGridPainter extends CustomPainter {
  final Color lineColor;
  const _ArchGridPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;
    const step = 24.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ArchGridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}
