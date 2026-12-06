import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_services.dart';
import '../../../core/theme/syncognix_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 850),
    );
    _fade = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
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
        Future<void>.delayed(const Duration(milliseconds: 900)),
      ]);
    } catch (_) {
      await Future<void>.delayed(const Duration(milliseconds: 900));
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

    return Scaffold(
      backgroundColor: isDark ? SyncognixColors.background : SyncognixColors.lightBackground,
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: ScaleTransition(
            scale: _scale,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
                    decoration: BoxDecoration(
                      color: SyncognixColors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: SyncognixColors.primaryGreen.withValues(alpha: 0.45),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: SyncognixColors.primaryGreen.withValues(alpha: isDark ? 0.22 : 0.16),
                          blurRadius: 32,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Image.asset(
                      'assets/brand/Syncognix-Logo.jpeg',
                      width: 220,
                      cacheWidth: (220 * MediaQuery.devicePixelRatioOf(context)).round().clamp(220, 880),
                      filterQuality: FilterQuality.medium,
                      fit: BoxFit.contain,
                      semanticLabel: 'Syncognix Logo',
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'INNOVATE · TRANSFORM · THRIVE',
                    style: TextStyle(
                      color: SyncognixColors.accentLabel(context),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.2,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: isDark ? SyncognixColors.primaryGreen : SyncognixColors.brandTo,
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
