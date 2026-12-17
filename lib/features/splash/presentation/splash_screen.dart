import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';

/// Syncognix V1.5 Iconic Launch Screen
/// Ultra-clean Apple/Linear-inspired 2-stage brand choreography:
/// Stage 1: Bold pure floating 'S' SVG mark on full-bleed dark/light canvas
/// Stage 2: Smooth spatial morph into bold pure 'syncognix' SVG wordmark
/// Top Edge: Signature slim luminous emerald-gradient accent bar
/// Zero boxes, zero spinners, zero visual clutter.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _topBarWidth;
  late final Animation<double> _markOpacity;
  late final Animation<double> _markScale;
  late final Animation<double> _wordmarkOpacity;
  late final Animation<double> _wordmarkScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );

    // Sleek emerald bar starts on the left edge (like the brand mockup) and glides smoothly across
    _topBarWidth = Tween<double>(begin: 0.24, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.96, curve: Cubic(0.22, 1.0, 0.36, 1.0)),
      ),
    );

    // Stage 1: Iconic S-Mark fades in, holds with quiet confidence, then gracefully yields
    _markOpacity = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.0, end: 1.0)
            .chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 22,
      ),
      TweenSequenceItem(
        tween: ConstantTween(1.0),
        weight: 28,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.0)
            .chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 16,
      ),
      TweenSequenceItem(
        tween: ConstantTween(0.0),
        weight: 34,
      ),
    ]).animate(_controller);

    _markScale = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 0.84, end: 1.0)
            .chain(CurveTween(curve: const Cubic(0.16, 1.0, 0.3, 1.0))),
        weight: 42,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 0.88)
            .chain(CurveTween(curve: Curves.easeInCubic)),
        weight: 24,
      ),
      TweenSequenceItem(
        tween: ConstantTween(0.88),
        weight: 34,
      ),
    ]).animate(_controller);

    // Stage 2: Bold transparent 'syncognix' SVG wordmark smoothly reveals dead-center
    _wordmarkOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.56, 0.82, curve: Curves.easeOutCubic),
    );

    _wordmarkScale = Tween<double>(begin: 0.91, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.56, 0.88, curve: Cubic(0.16, 1.0, 0.3, 1.0)),
      ),
    );

    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    try {
      await Future.wait([
        AppServices.instance
            .initialize()
            .timeout(const Duration(seconds: 4), onTimeout: () {}),
        Future<void>.delayed(Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 530)),
      ]);
    } catch (_) {
      // Storage failure should never trap visitors on the splash screen.
    }
    if (mounted) {
      context.go('/');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);
    final bgColor = isDark ? const Color(0xFF0A0D0C) : SyncognixColors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // Signature slim top-edge emerald accent bar matching the brand sample screens
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: AnimatedBuilder(
                animation: _topBarWidth,
                builder: (context, _) => Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: _topBarWidth.value,
                    child: Container(
                      height: 3.0,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            SyncognixColors.mint,
                            SyncognixColors.brandFrom,
                            SyncognixColors.brandTo,
                          ],
                        ),
                        borderRadius: const BorderRadius.horizontal(
                          right: Radius.circular(999),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: SyncognixColors.brandFrom.withValues(
                              alpha: isDark ? 0.55 : 0.28,
                            ),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Dead-center pure Stage 1 (Bold S Mark) -> Stage 2 (Bold syncognix Wordmark)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 36),
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Stage 1: Pure bold floating S monogram (no box, no border, no clutter)
                      Opacity(
                        opacity: _markOpacity.value,
                        child: Transform.scale(
                          scale: _markScale.value,
                          child: const SyncognixMark(
                            size: 112,
                            showContainer: false,
                          ),
                        ),
                      ),
                      // Stage 2: Pure bold floating syncognix SVG wordmark
                      Opacity(
                        opacity: _wordmarkOpacity.value,
                        child: Transform.scale(
                          scale: _wordmarkScale.value,
                          child: const SyncognixWordmark(height: 46),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
