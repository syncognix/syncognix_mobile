import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/syncognix_theme.dart';

class LiquidGlassNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const LiquidGlassNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}

/// True Apple iOS 26 / Instagram-inspired Floating Liquid Glass Navigation Capsule.
/// Features real-time Gaussian BackdropFilter frosting, specular rim refraction,
/// subtle emerald optical depth, and a fluid spring-gliding liquid lens pill.
class LiquidGlassNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<LiquidGlassNavItem> items;

  const LiquidGlassNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.52 : 0.14),
                    blurRadius: isDark ? 30 : 24,
                    spreadRadius: isDark ? -4 : -2,
                    offset: const Offset(0, 12),
                  ),
                  if (isDark)
                    BoxShadow(
                      color: SyncognixColors.primaryGreen.withValues(alpha: 0.08),
                      blurRadius: 24,
                      offset: const Offset(0, 2),
                    ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
                  child: CustomPaint(
                    foregroundPainter: _LiquidGlassRimPainter(isDark: isDark),
                    child: Container(
                      height: 66,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: isDark
                              ? [
                                  const Color(0xFF222D28).withValues(alpha: 0.62),
                                  const Color(0xFF0E1412).withValues(alpha: 0.74),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.76),
                                  const Color(0xFFE9F2EE).withValues(alpha: 0.64),
                                ],
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final slotWidth =
                              constraints.maxWidth / items.length;
                          return Stack(
                            children: [
                              // Fluid sliding Liquid Glass Lens Pill behind active tab
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 360),
                                curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                                left: currentIndex * slotWidth,
                                top: 0,
                                bottom: 0,
                                width: slotWidth,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: LinearGradient(
                                      begin: Alignment.topCenter,
                                      end: Alignment.bottomCenter,
                                      colors: isDark
                                          ? [
                                              Colors.white.withValues(alpha: 0.17),
                                              SyncognixColors.primaryGreen
                                                  .withValues(alpha: 0.14),
                                            ]
                                          : [
                                              Colors.white.withValues(alpha: 0.94),
                                              Colors.white.withValues(alpha: 0.72),
                                            ],
                                    ),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.22)
                                          : Colors.white.withValues(alpha: 0.96),
                                      width: 0.9,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isDark
                                            ? SyncognixColors.primaryGreen
                                                .withValues(alpha: 0.16)
                                            : Colors.black
                                                .withValues(alpha: 0.08),
                                        blurRadius: 12,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // 5 Tactile Glass Tab Slots
                              Row(
                                children: List.generate(items.length, (i) {
                                  final item = items[i];
                                  final selected = i == currentIndex;
                                  final activeColor = isDark
                                      ? SyncognixColors.white
                                      : SyncognixColors.lightInk;
                                  final inactiveColor = isDark
                                      ? SyncognixColors.mist
                                          .withValues(alpha: 0.62)
                                      : SyncognixColors.lightInk
                                          .withValues(alpha: 0.56);

                                  return Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        HapticFeedback.selectionClick();
                                        onTap(i);
                                      },
                                      child: Semantics(
                                        selected: selected,
                                        button: true,
                                        label: item.label,
                                        child: AnimatedScale(
                                          scale: selected ? 1.04 : 1.0,
                                          duration: const Duration(
                                            milliseconds: 220,
                                          ),
                                          curve: Curves.easeOutBack,
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                selected
                                                    ? item.activeIcon
                                                    : item.icon,
                                                size: 22,
                                                color: selected
                                                    ? activeColor
                                                    : inactiveColor,
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.label,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: selected
                                                      ? FontWeight.w700
                                                      : FontWeight.w500,
                                                  color: selected
                                                      ? (isDark
                                                          ? SyncognixColors
                                                              .primaryGreen
                                                          : SyncognixColors
                                                              .brandTo)
                                                      : inactiveColor,
                                                  letterSpacing: 0.1,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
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

/// Paints an authentic Apple Liquid Glass specular rim stroke:
/// luminous top crescent sheen transitioning into subtle emerald reflection at bottom.
class _LiquidGlassRimPainter extends CustomPainter {
  final bool isDark;
  const _LiquidGlassRimPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.6),
      Radius.circular(size.height / 2),
    );

    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? [
                Colors.white.withValues(alpha: 0.42),
                Colors.white.withValues(alpha: 0.08),
                SyncognixColors.primaryGreen.withValues(alpha: 0.24),
              ]
            : [
                Colors.white.withValues(alpha: 0.96),
                Colors.white.withValues(alpha: 0.45),
                SyncognixColors.brandTo.withValues(alpha: 0.22),
              ],
        stops: const [0.0, 0.50, 1.0],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
