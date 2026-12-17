import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/syncognix_theme.dart';

/// Best-practice Right-Side Slide-In Liquid Glass Drawer (replaces bottom sheets).
/// Slides smoothly from the right edge with frosted backdrop blur, left-rounded corners,
/// swipe-right-to-dismiss gesture, and a clean header with close button.
Future<T?> showRightSideDrawer<T>({
  required BuildContext context,
  required String title,
  String? subtitle,
  Widget? leading,
  required WidgetBuilder builder,
  double maxWidth = 410,
}) {
  HapticFeedback.selectionClick();
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: title,
    barrierColor: Colors.black.withValues(alpha: 0.44),
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 280),
    pageBuilder: (dialogCtx, _, __) {
      return _RightSideDrawerFrame(
        title: title,
        subtitle: subtitle,
        leading: leading,
        maxWidth: maxWidth,
        child: builder(dialogCtx),
      );
    },
    transitionBuilder: (dialogCtx, anim, secondaryAnim, child) {
      final curved = CurvedAnimation(
        parent: anim,
        curve: const Cubic(0.16, 1.0, 0.3, 1.0),
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: anim, curve: Curves.easeOut),
        ),
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _RightSideDrawerFrame extends StatefulWidget {
  final String title;
  final String? subtitle;
  final Widget? leading;
  final double maxWidth;
  final Widget child;

  const _RightSideDrawerFrame({
    required this.title,
    this.subtitle,
    this.leading,
    required this.maxWidth,
    required this.child,
  });

  @override
  State<_RightSideDrawerFrame> createState() => _RightSideDrawerFrameState();
}

class _RightSideDrawerFrameState extends State<_RightSideDrawerFrame> {
  double _dragOffset = 0;

  @override
  Widget build(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);
    final screenWidth = MediaQuery.sizeOf(context).width;
    final drawerWidth = math.min(
        screenWidth < 420 ? screenWidth : screenWidth * 0.90, widget.maxWidth);
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final availableHeight = MediaQuery.sizeOf(context).height -
        keyboard -
        MediaQuery.paddingOf(context).vertical;
    final compact = availableHeight < 360;

    return Align(
      alignment: Alignment.centerRight,
      child: GestureDetector(
        onHorizontalDragUpdate: (details) {
          if (details.delta.dx > 0 || _dragOffset > 0) {
            setState(() {
              _dragOffset =
                  (_dragOffset + details.delta.dx).clamp(0.0, drawerWidth);
            });
          }
        },
        onHorizontalDragEnd: (details) {
          if (_dragOffset > drawerWidth * 0.28 ||
              (details.primaryVelocity ?? 0) > 480) {
            Navigator.of(context).pop();
          } else {
            setState(() => _dragOffset = 0);
          }
        },
        child: AnimatedContainer(
          duration: _dragOffset == 0
              ? const Duration(milliseconds: 220)
              : Duration.zero,
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(_dragOffset, 0, 0),
          width: drawerWidth,
          height: double.infinity,
          child: ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(28),
            ),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 9, sigmaY: 9),
              child: Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF0E1513).withValues(alpha: 0.90)
                      : SyncognixColors.white.withValues(alpha: 0.93),
                  borderRadius: const BorderRadius.horizontal(
                    left: Radius.circular(28),
                  ),
                  border: Border(
                    left: BorderSide(
                      color: isDark
                          ? Colors.white.withValues(alpha: 0.16)
                          : SyncognixColors.lightBorder,
                      width: 1.1,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                          Colors.black.withValues(alpha: isDark ? 0.55 : 0.16),
                      blurRadius: 34,
                      offset: const Offset(-8, 0),
                    ),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: SafeArea(
                    child: Padding(
                        padding: EdgeInsets.only(bottom: keyboard),
                        child: MediaQuery.removeViewInsets(
                            context: context,
                            removeBottom: true,
                            child: Column(
                              children: [
                                if (availableHeight >= 160)
                                  Padding(
                                    padding: compact
                                        ? const EdgeInsets.symmetric(
                                            horizontal: 12)
                                        : const EdgeInsets.fromLTRB(
                                            20, 10, 12, 8),
                                    child: Row(
                                      children: [
                                        if (widget.leading != null) ...[
                                          widget.leading!,
                                          const SizedBox(width: 12),
                                        ],
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                widget.title,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  color: SyncognixColors
                                                      .textPrimary(context),
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 17,
                                                  letterSpacing: -0.2,
                                                ),
                                              ),
                                              if (!compact &&
                                                  widget.subtitle != null) ...[
                                                const SizedBox(height: 2),
                                                Text(
                                                  widget.subtitle!,
                                                  maxLines: 1,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    color: SyncognixColors
                                                        .textSecondary(context),
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          tooltip: 'Close',
                                          onPressed: () =>
                                              Navigator.of(context).pop(),
                                          icon: Icon(
                                            Icons.close_rounded,
                                            color:
                                                SyncognixColors.textSecondary(
                                                    context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Divider(
                                  height: 1,
                                  color: SyncognixColors.border(context)
                                      .withValues(alpha: 0.7),
                                ),
                                Expanded(child: widget.child),
                              ],
                            ))),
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
