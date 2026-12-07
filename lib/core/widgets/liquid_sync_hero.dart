import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/syncognix_theme.dart';
import 'syncognix_motion.dart';
import 'syncognix_widgets.dart';

/// Steve Jobs-inspired Living Liquid Syncing Hero Stage.
/// Features a 120Hz custom-painted organic liquid-mercury syncing core around the
/// Syncognix 'S' vector mark, concentric glass ripple waves, a kinetic 2-word quote,
/// and tactile liquid-glass actions — zero text bloat.
class LiquidSyncHero extends StatefulWidget {
  final VoidCallback onStartProject;
  final VoidCallback onExploreServices;

  const LiquidSyncHero({
    super.key,
    required this.onStartProject,
    required this.onExploreServices,
  });

  @override
  State<LiquidSyncHero> createState() => _LiquidSyncHeroState();
}

class _LiquidSyncHeroState extends State<LiquidSyncHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _liquidCtrl;
  Timer? _quoteTimer;
  int _quoteIndex = 0;

  static const _quotes = [
    ('Sync.', 'Scale.'),
    ('Think.', 'Build.'),
    ('Craft.', 'Ship.'),
    ('Dream.', 'Launch.'),
  ];

  @override
  void initState() {
    super.initState();
    _liquidCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    )..repeat();

    _quoteTimer = Timer.periodic(const Duration(milliseconds: 3200), (_) {
      if (!mounted) return;
      setState(() => _quoteIndex = (_quoteIndex + 1) % _quotes.length);
    });
  }

  @override
  void dispose() {
    _quoteTimer?.cancel();
    _liquidCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 380;
    final quote = _quotes[_quoteIndex];

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF060E0B),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: SyncognixColors.primaryGreen.withValues(alpha: 0.28),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF040A08).withValues(alpha: 0.42),
                blurRadius: 36,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Subtle dark architectural depth backdrop
              Positioned.fill(
                child: Opacity(
                  opacity: 0.34,
                  child: Image.asset(
                    'assets/images/v15/hero_studio.jpg',
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.medium,
                  ),
                ),
              ),

              // Real-time organic Liquid Syncing Animation canvas
              Positioned.fill(
                child: AnimatedBuilder(
                  animation: _liquidCtrl,
                  builder: (context, _) => CustomPaint(
                    painter: _LiquidSyncPainter(progress: _liquidCtrl.value),
                  ),
                ),
              ),

              // Foreground minimalist stage
              Padding(
                padding: EdgeInsets.fromLTRB(
                  isCompact ? 18 : 24,
                  isCompact ? 22 : 28,
                  isCompact ? 18 : 24,
                  isCompact ? 20 : 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Living Liquid-Glass Sync Core with floating Syncognix 'S' Mark
                    SizedBox(
                      height: isCompact ? 132 : 154,
                      child: Center(
                        child: AnimatedBuilder(
                          animation: _liquidCtrl,
                          builder: (context, child) {
                            final t = _liquidCtrl.value * 2 * math.pi;
                            final breathe = 1.0 + 0.032 * math.sin(t * 2);
                            return Transform.scale(
                              scale: breathe,
                              child: child,
                            );
                          },
                          child: ClipOval(
                            child: BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                              child: Container(
                                width: isCompact ? 82 : 94,
                                height: isCompact ? 82 : 94,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: [
                                      Colors.white.withValues(alpha: 0.22),
                                      SyncognixColors.brandFrom
                                          .withValues(alpha: 0.14),
                                      const Color(0xFF07110D)
                                          .withValues(alpha: 0.65),
                                    ],
                                  ),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.34),
                                    width: 1.2,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: SyncognixColors.mint
                                          .withValues(alpha: 0.32),
                                      blurRadius: 28,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: SyncognixMark(
                                  size: isCompact ? 42 : 48,
                                  showContainer: false,
                                  forceWhite: true,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Iconic 2-Word Kinetic Quote (Apple Keynote vertical transition)
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 520),
                      switchInCurve: const Cubic(0.16, 1.0, 0.3, 1.0),
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: SlideTransition(
                          position: Tween<Offset>(
                            begin: const Offset(0, 0.24),
                            end: Offset.zero,
                          ).animate(anim),
                          child: child,
                        ),
                      ),
                      child: FittedBox(
                        key: ValueKey(_quoteIndex),
                        fit: BoxFit.scaleDown,
                        child: Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${quote.$1} ',
                                style: const TextStyle(
                                  color: SyncognixColors.white,
                                ),
                              ),
                              TextSpan(
                                text: quote.$2,
                                style: const TextStyle(
                                  color: SyncognixColors.mint,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isCompact ? 38 : 44,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -1.6,
                            height: 1.04,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Single clean whisper line — zero paragraphs
                    Text(
                      'Your next move. Made real.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: SyncognixColors.mist.withValues(alpha: 0.78),
                        fontSize: isCompact ? 13.5 : 14.5,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 22),

                    // Sculpted Dual Action Row
                    Row(
                      children: [
                        Expanded(
                          child: SyncognixPrimaryButton(
                            label: 'Start Project',
                            icon: Icons.arrow_forward_rounded,
                            fullWidth: true,
                            onPressed: widget.onStartProject,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: SpringTapScale(
                            onTap: widget.onExploreServices,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                                child: Container(
                                  height: 48,
                                  alignment: Alignment.center,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withValues(alpha: 0.10),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color:
                                          Colors.white.withValues(alpha: 0.24),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.grid_view_rounded,
                                        size: 16,
                                        color: SyncognixColors.mint,
                                      ),
                                      SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          '146 Services',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: SyncognixColors.white,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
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

/// Custom 120Hz Liquid Sync Painter:
/// Renders organic Fourier-morphing emerald liquid droplets, orbiting liquid nodes,
/// harmonic syncing silk waves, and expanding glass sonar rings.
class _LiquidSyncPainter extends CustomPainter {
  final double progress;
  const _LiquidSyncPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;
    final center = Offset(size.width * 0.5, size.height * 0.32);

    // 1. Soft breathing liquid aurora blobs (two opposing droplets orbiting into sync)
    final orbitX = size.width * 0.24;
    final orbitY = 26.0;
    final p1 = Offset(
      center.dx + math.cos(t) * orbitX,
      center.dy + math.sin(t * 2) * orbitY,
    );
    final p2 = Offset(
      center.dx - math.cos(t) * orbitX,
      center.dy - math.sin(t * 2) * orbitY,
    );

    final glow1 = Paint()
      ..color = SyncognixColors.mint.withValues(alpha: 0.30)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 46);
    final glow2 = Paint()
      ..color = SyncognixColors.brandTo.withValues(alpha: 0.38)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 52);

    canvas.drawCircle(p1, 76, glow1);
    canvas.drawCircle(p2, 84, glow2);

    // 2. Three delicate harmonic liquid syncing ribbons flowing through the core
    for (var wave = 0; wave < 3; wave++) {
      final path = Path();
      final amp = 14.0 + wave * 6.0;
      final phase = t * (wave.isEven ? 1.0 : -1.0) + wave * 1.4;
      for (double x = 0; x <= size.width; x += 6) {
        final nx = x / size.width;
        final envelope = math.sin(nx * math.pi);
        final y = center.dy +
            math.sin(nx * 2.4 * math.pi + phase) * amp * envelope +
            math.cos(nx * 4.0 * math.pi - t) * (amp * 0.35) * envelope;
        if (x == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      final ribbonPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = wave == 0 ? 1.5 : 1.0
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            SyncognixColors.mint.withValues(alpha: wave == 0 ? 0.42 : 0.22),
            SyncognixColors.primaryGreen
                .withValues(alpha: wave == 0 ? 0.50 : 0.25),
            Colors.transparent,
          ],
          stops: const [0.0, 0.32, 0.68, 1.0],
        ).createShader(Rect.fromLTWH(0, center.dy - 40, size.width, 80));
      canvas.drawPath(path, ribbonPaint);
    }

    // 3. Organic Fourier-harmonic liquid mercury halo morphing around the central S orb
    final blobPath = Path();
    const steps = 64;
    const baseRadius = 64.0;
    for (var i = 0; i <= steps; i++) {
      final angle = (i / steps) * 2 * math.pi;
      final r = baseRadius +
          6.5 * math.sin(3 * angle + t * 2) +
          4.2 * math.cos(5 * angle - t * 3) +
          3.0 * math.sin(2 * angle + t);
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        blobPath.moveTo(pt.dx, pt.dy);
      } else {
        blobPath.lineTo(pt.dx, pt.dy);
      }
    }
    blobPath.close();

    final blobFill = Paint()
      ..shader = RadialGradient(
        colors: [
          SyncognixColors.mint.withValues(alpha: 0.26),
          SyncognixColors.brandTo.withValues(alpha: 0.10),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: baseRadius + 16));
    canvas.drawPath(blobPath, blobFill);

    final blobRim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = SweepGradient(
        transform: GradientRotation(t),
        colors: [
          SyncognixColors.mint.withValues(alpha: 0.65),
          Colors.white.withValues(alpha: 0.14),
          SyncognixColors.brandFrom.withValues(alpha: 0.55),
          Colors.white.withValues(alpha: 0.10),
          SyncognixColors.mint.withValues(alpha: 0.65),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: baseRadius + 10));
    canvas.drawPath(blobPath, blobRim);

    // 4. Concentric liquid-sync ripple ring expanding softly outward
    for (var ring = 0; ring < 2; ring++) {
      final phase = (progress * 2 + ring * 0.5) % 1.0;
      final radius = 48.0 + phase * 86.0;
      final opacity = (1.0 - phase) * 0.24;
      final ringPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = SyncognixColors.mint.withValues(alpha: opacity);
      canvas.drawCircle(center, radius, ringPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _LiquidSyncPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
