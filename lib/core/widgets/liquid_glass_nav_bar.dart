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

/// True Apple iOS 26 / Instagram-inspired Transparent Liquid Glass Navigation Pill.
/// Uses ultra-low optical tinting over a strong real-time BackdropFilter Gaussian blur
/// so scrolling photography and color refract directly through the capsule, accented by
/// a luminous double-specular glass rim and a fluid sliding liquid-droplet active lens.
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
        padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
        child: Center(
          heightFactor: 1.0,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.10),
                    blurRadius: isDark ? 26 : 20,
                    spreadRadius: -4,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                  child: CustomPaint(
                    foregroundPainter: _LiquidGlassOpticalPainter(
                      isDark: isDark,
                    ),
                    child: Container(
                      height: 60,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        // Ultra-low alpha so background imagery genuinely blurs & shines through
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: isDark
                              ? [
                                  Colors.white.withValues(alpha: 0.11),
                                  const Color(0xFF0A1410)
                                      .withValues(alpha: 0.24),
                                  Colors.white.withValues(alpha: 0.04),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.50),
                                  Colors.white.withValues(alpha: 0.28),
                                  const Color(0xFFEAF4F0)
                                      .withValues(alpha: 0.36),
                                ],
                          stops: const [0.0, 0.55, 1.0],
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final slotWidth =
                              constraints.maxWidth / items.length;
                          return Stack(
                            children: [
                              // Sliding Translucent Liquid Glass Droplet Lens
                              AnimatedPositioned(
                                duration: const Duration(milliseconds: 340),
                                curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                                left: currentIndex * slotWidth,
                                top: 0,
                                bottom: 0,
                                width: slotWidth,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(999),
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: isDark
                                          ? [
                                              Colors.white
                                                  .withValues(alpha: 0.22),
                                              SyncognixColors.primaryGreen
                                                  .withValues(alpha: 0.14),
                                              Colors.white
                                                  .withValues(alpha: 0.06),
                                            ]
                                          : [
                                              Colors.white
                                                  .withValues(alpha: 0.72),
                                              Colors.white
                                                  .withValues(alpha: 0.38),
                                              SyncognixColors.primaryGreen
                                                  .withValues(alpha: 0.12),
                                            ],
                                    ),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.white.withValues(alpha: 0.30)
                                          : Colors.white
                                              .withValues(alpha: 0.88),
                                      width: 0.9,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.08)
                                            : Colors.black
                                                .withValues(alpha: 0.06),
                                        blurRadius: 10,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              // Pure Icon-Forward Liquid Glass Tabs (Instagram / iOS 26 style)
                              Row(
                                children: List.generate(items.length, (i) {
                                  final item = items[i];
                                  final selected = i == currentIndex;
                                  final activeColor = isDark
                                      ? Colors.white
                                      : const Color(0xFF0E1B16);
                                  final inactiveColor = isDark
                                      ? Colors.white.withValues(alpha: 0.68)
                                      : const Color(0xFF0E1B16)
                                          .withValues(alpha: 0.56);

                                  return Expanded(
                                    child: Tooltip(
                                      message: item.label,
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
                                          child: Center(
                                            child: AnimatedScale(
                                              scale: selected ? 1.12 : 1.0,
                                              duration: const Duration(
                                                milliseconds: 220,
                                              ),
                                              curve: Curves.easeOutBack,
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    selected
                                                        ? item.activeIcon
                                                        : item.icon,
                                                    size: 24,
                                                    color: selected
                                                        ? activeColor
                                                        : inactiveColor,
                                                  ),
                                                  const SizedBox(height: 3),
                                                  AnimatedContainer(
                                                    duration: const Duration(
                                                      milliseconds: 220,
                                                    ),
                                                    width: selected ? 14 : 0,
                                                    height: 2.5,
                                                    decoration: BoxDecoration(
                                                      color: isDark
                                                          ? SyncognixColors.mint
                                                          : SyncognixColors
                                                              .brandTo,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                        999,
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

/// Paints optical Apple Liquid Glass specular edge refraction:
/// crisp white-luminous upper crescent + faint emerald lower bounce light.
class _LiquidGlassOpticalPainter extends CustomPainter {
  final bool isDark;
  const _LiquidGlassOpticalPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final radius = Radius.circular(size.height / 2);

    // 1. Subtle top inner glass sheen strip
    final sheenRect = Rect.fromLTWH(16, 1.5, size.width - 32, size.height * 0.34);
    final sheenPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Colors.white.withValues(alpha: isDark ? 0.16 : 0.42),
          Colors.white.withValues(alpha: 0.0),
        ],
      ).createShader(sheenRect);
    canvas.drawRRect(
      RRect.fromRectAndRadius(sheenRect, Radius.circular(size.height * 0.25)),
      sheenPaint,
    );

    // 2. Outer refractive rim
    final outerRRect = RRect.fromRectAndRadius(rect.deflate(0.65), radius);
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.25
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? [
                Colors.white.withValues(alpha: 0.56),
                Colors.white.withValues(alpha: 0.10),
                SyncognixColors.mint.withValues(alpha: 0.34),
              ]
            : [
                Colors.white.withValues(alpha: 0.96),
                Colors.white.withValues(alpha: 0.35),
                SyncognixColors.brandTo.withValues(alpha: 0.24),
              ],
        stops: const [0.0, 0.52, 1.0],
      ).createShader(rect);

    canvas.drawRRect(outerRRect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassOpticalPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}
