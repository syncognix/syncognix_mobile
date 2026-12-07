import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _topBarProgress;
  late final Animation<double> _markScale;
  late final Animation<double> _markFade;
  late final Animation<double> _wordmarkFade;
  late final Animation<Offset> _wordmarkSlide;
  late final Animation<double> _taglineFade;
  late final Animation<double> _glowPulse;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1450),
    );

    _topBarProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.92, curve: Curves.easeInOutCubic),
    );

    _markScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOutBack),
      ),
    );

    _markFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.30, curve: Curves.easeOut),
    );

    _wordmarkFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.35, 0.72, curve: Curves.easeOutCubic),
    );

    _wordmarkSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _taglineFade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.58, 0.92, curve: Curves.easeOut),
    );

    _glowPulse = Tween<double>(begin: 0.55, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.10, 0.85, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    // Initialize backend services after the first frame paints so startup never drops frames.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _bootstrap();
    });
  }

  Future<void> _bootstrap() async {
    try {
      await Future.wait([
        AppServices.instance
            .initialize()
            .timeout(const Duration(seconds: 4), onTimeout: () {}),
        Future<void>.delayed(const Duration(milliseconds: 1450)),
      ]);
    } catch (_) {
      await Future<void>.delayed(const Duration(milliseconds: 1100));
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
          // Subtle ambient radial brand glow behind the centerpiece
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _glowPulse,
              builder: (context, _) {
                return DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -0.06),
                      radius: 0.78,
                      colors: [
                        SyncognixColors.brandFrom.withValues(
                          alpha: (isDark ? 0.16 : 0.10) * _glowPulse.value,
                        ),
                        SyncognixColors.brandTo.withValues(
                          alpha: (isDark ? 0.05 : 0.03) * _glowPulse.value,
                        ),
                        bgColor.withValues(alpha: 0),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                  ),
                );
              },
            ),
          ),

          // Signature emerald-gradient top accent progress bar (matches brand motion spec)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: AnimatedBuilder(
                animation: _topBarProgress,
                builder: (context, _) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 0.22 + (0.78 * _topBarProgress.value),
                      child: Container(
                        height: 3.5,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              SyncognixColors.brandFrom,
                              SyncognixColors.primaryGreen,
                              SyncognixColors.brandTo,
                            ],
                          ),
                          borderRadius: const BorderRadius.horizontal(
                            right: Radius.circular(999),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: SyncognixColors.brandFrom
                                  .withValues(alpha: isDark ? 0.65 : 0.35),
                              blurRadius: 12,
                              spreadRadius: 0.5,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Centerpiece: S Monogram + Transparent Wordmark + Tagline
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FadeTransition(
                    opacity: _markFade,
                    child: ScaleTransition(
                      scale: _markScale,
                      child: const SyncognixMark(
                        size: 86,
                        showContainer: true,
                        glowing: true,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  FadeTransition(
                    opacity: _wordmarkFade,
                    child: SlideTransition(
                      position: _wordmarkSlide,
                      child: const SyncognixWordmark(height: 44),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FadeTransition(
                    opacity: _taglineFade,
                    child: Text(
                      'INNOVATE · TRANSFORM · THRIVE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: SyncognixColors.accentLabel(context),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Minimal footer pulse indicator
          Positioned(
            left: 0,
            right: 0,
            bottom: 40,
            child: SafeArea(
              top: false,
              child: FadeTransition(
                opacity: _taglineFade,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.0,
                        color: isDark
                            ? SyncognixColors.primaryGreen
                            : SyncognixColors.brandTo,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'syncognix.com',
                      style: TextStyle(
                        color: SyncognixColors.textSecondary(context)
                            .withValues(alpha: 0.72),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
