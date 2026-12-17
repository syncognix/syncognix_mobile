import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/syncognix_theme.dart';

/// Apple/Linear-grade tactile spring press micro-interaction.
/// Uses Listener so it composes seamlessly with InkWell, Buttons, and ScrollViews
/// without competing in the gesture arena.
class SpringTapScale extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double pressedScale;
  final bool haptic;

  const SpringTapScale({
    super.key,
    required this.child,
    this.onTap,
    this.pressedScale = 0.97,
    this.haptic = true,
  });

  @override
  State<SpringTapScale> createState() => _SpringTapScaleState();
}

class _SpringTapScaleState extends State<SpringTapScale> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final scaled = AnimatedScale(
      scale: _pressed ? widget.pressedScale : 1.0,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : Duration(milliseconds: _pressed ? 105 : 230),
      curve: _pressed ? Curves.easeOutCubic : Curves.easeOutBack,
      child: widget.child,
    );

    if (widget.onTap == null) {
      return Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: scaled,
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) => setState(() => _pressed = false),
      onTapCancel: () => setState(() => _pressed = false),
      onTap: () {
        if (widget.haptic) {
          HapticFeedback.selectionClick();
        }
        widget.onTap?.call();
      },
      child: scaled,
    );
  }
}

class PartnerBrandItem {
  final String name;
  final String assetSlug;
  const PartnerBrandItem(this.name, this.assetSlug);

  String get svgAsset => 'assets/partners/$assetSlug.svg';
}

/// Apple/Stripe-style smooth infinite dual-row partner logo marquee with edge fade masks.
class DualPartnerMarquee extends StatelessWidget {
  final List<PartnerBrandItem> rowOne;
  final List<PartnerBrandItem> rowTwo;

  const DualPartnerMarquee({
    super.key,
    required this.rowOne,
    required this.rowTwo,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          Colors.white,
          Colors.white,
          Colors.transparent,
        ],
        stops: [0.0, 0.07, 0.93, 1.0],
      ).createShader(bounds),
      blendMode: BlendMode.dstIn,
      child: Column(
        children: [
          _MarqueeLane(items: rowOne, reverse: false, secondsPerCycle: 36),
          const SizedBox(height: 10),
          _MarqueeLane(items: rowTwo, reverse: true, secondsPerCycle: 42),
        ],
      ),
    );
  }
}

class _MarqueeLane extends StatefulWidget {
  final List<PartnerBrandItem> items;
  final bool reverse;
  final int secondsPerCycle;

  const _MarqueeLane({
    required this.items,
    required this.reverse,
    required this.secondsPerCycle,
  });

  @override
  State<_MarqueeLane> createState() => _MarqueeLaneState();
}

class _MarqueeLaneState extends State<_MarqueeLane>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.secondsPerCycle),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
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
    const pillWidth = 148.0;
    const spacing = 10.0;
    final setWidth = widget.items.length * (pillWidth + spacing);

    Widget buildTrack() {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: widget.items
            .map(
              (item) => Container(
                width: pillWidth,
                height: 46,
                margin: const EdgeInsets.only(right: spacing),
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: isDark
                      ? SyncognixColors.surface.withValues(alpha: 0.92)
                      : SyncognixColors.lightSurface,
                  borderRadius: BorderRadius.circular(13),
                  border: Border.all(
                    color: SyncognixColors.border(context)
                        .withValues(alpha: isDark ? 0.85 : 0.9),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: SyncognixColors.white,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black
                                .withValues(alpha: isDark ? 0.25 : 0.06),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ],
                      ),
                      child: SvgPicture.asset(
                        item.svgAsset,
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: SyncognixColors.textPrimary(context),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.1,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
            .toList(),
      );
    }

    final singleTrack = buildTrack();
    if (!_controller.isAnimating) {
      return SingleChildScrollView(
          scrollDirection: Axis.horizontal, child: singleTrack);
    }

    return SizedBox(
      height: 46,
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.centerLeft,
          maxWidth: double.infinity,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              final dx = widget.reverse
                  ? -setWidth + (_controller.value * setWidth)
                  : -(_controller.value * setWidth);
              return Transform.translate(
                offset: Offset(dx, 0),
                child: child,
              );
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [singleTrack, ExcludeSemantics(child: singleTrack)],
            ),
          ),
        ),
      ),
    );
  }
}
