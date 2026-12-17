import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/syncognix_theme.dart';
import '../theme/theme_provider.dart';
import 'syncognix_motion.dart';

class SyncognixWordmark extends StatelessWidget {
  final double height;
  final bool forceWhite;
  const SyncognixWordmark({
    super.key,
    this.height = 30,
    this.forceWhite = false,
  });

  @override
  Widget build(BuildContext context) {
    final useWhite = forceWhite || SyncognixColors.isDark(context);
    final asset = useWhite
        ? 'assets/brand/wordmark_white.svg'
        : 'assets/brand/wordmark_dark.svg';

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: SvgPicture.asset(
        asset,
        key: ValueKey(asset),
        height: height,
        fit: BoxFit.contain,
        semanticsLabel: 'Syncognix',
      ),
    );
  }
}

class SyncognixMark extends StatelessWidget {
  final double size;
  final bool showContainer;
  final bool glowing;
  final bool forceWhite;

  const SyncognixMark({
    super.key,
    this.size = 42,
    this.showContainer = false,
    this.glowing = false,
    this.forceWhite = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);
    final useWhite = forceWhite || isDark;
    final asset = useWhite
        ? 'assets/brand/s_mark_white.svg'
        : 'assets/brand/s_mark_dark.svg';

    final img = AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: SvgPicture.asset(
        asset,
        key: ValueKey(asset),
        height: showContainer ? size * 0.58 : size,
        fit: BoxFit.contain,
        semanticsLabel: 'Syncognix Mark',
      ),
    );

    if (!showContainer) return img;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: forceWhite
            ? const Color(0xFF0E1B16).withValues(alpha: 0.78)
            : (isDark
                ? SyncognixColors.surfaceElevated
                : SyncognixColors.lightSurface),
        borderRadius: BorderRadius.circular(size * 0.28),
        border: Border.all(
          color: SyncognixColors.primaryGreen
              .withValues(alpha: useWhite ? 0.42 : 0.30),
          width: 1.2,
        ),
        boxShadow: glowing
            ? [
                BoxShadow(
                  color: SyncognixColors.primaryGreen
                      .withValues(alpha: useWhite ? 0.24 : 0.16),
                  blurRadius: 24,
                  spreadRadius: 1,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: img,
    );
  }
}

/// Subtle giant vector 'S' architectural watermark for flagship brand surfaces.
class SyncognixWatermark extends StatelessWidget {
  final double size;
  final double opacity;
  final bool forceWhite;

  const SyncognixWatermark({
    super.key,
    this.size = 200,
    this.opacity = 0.055,
    this.forceWhite = false,
  });

  @override
  Widget build(BuildContext context) {
    final useWhite = forceWhite || SyncognixColors.isDark(context);
    final asset = useWhite
        ? 'assets/brand/s_mark_white.svg'
        : 'assets/brand/s_mark_dark.svg';
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: SvgPicture.asset(
          asset,
          height: size,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = SyncognixColors.isDark(context);

    return IconButton(
      tooltip: isDark ? 'Switch to light theme' : 'Switch to dark theme',
      onPressed: () => ref
          .read(themeModeProvider.notifier)
          .setThemeMode(isDark ? ThemeMode.light : ThemeMode.dark),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 380),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          return RotationTransition(
            turns: Tween<double>(begin: 0.72, end: 1.0).animate(animation),
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.65, end: 1.0).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
          );
        },
        child: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey(isDark),
          color:
              isDark ? SyncognixColors.primaryGreen : SyncognixColors.brandTo,
          size: 21,
        ),
      ),
    );
  }
}

class SyncognixBadge extends StatelessWidget {
  final String label;
  final IconData? icon;
  final Color? color;
  const SyncognixBadge({super.key, required this.label, this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);
    final c = color ??
        (isDark ? SyncognixColors.primaryGreen : SyncognixColors.brandTo);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: c.withValues(alpha: isDark ? 0.14 : 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withValues(alpha: isDark ? 0.35 : 0.30)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: c),
            const SizedBox(width: 6),
          ] else ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: c, shape: BoxShape.circle),
            ),
            const SizedBox(width: 7),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: color != null ? c : SyncognixColors.accentLabel(context),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

class SyncognixPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool fullWidth;

  const SyncognixPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      onPressed: loading ? null : onPressed,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        minimumSize: const Size(48, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      child: loading
          ? Semantics(
              label: 'Loading',
              child: const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2.5)))
          : _ButtonLabel(label, icon),
    );
    return fullWidth ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class _ButtonLabel extends StatelessWidget {
  const _ButtonLabel(this.label, this.icon);
  final String label;
  final IconData? icon;
  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[Icon(icon, size: 19), const SizedBox(width: 8)],
        Flexible(
            child: Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15, fontWeight: FontWeight.w700))),
      ]);
}

class SyncognixOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool fullWidth;

  const SyncognixOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          side: BorderSide(
              color:
                  SyncognixColors.brandAccent(context).withValues(alpha: .5)),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: onPressed,
        child: _ButtonLabel(label, icon),
      ),
    );
  }
}

class SyncognixCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlighted;

  const SyncognixCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: highlighted
            ? SyncognixColors.brandAccent(context)
            : SyncognixColors.border(context),
        width: highlighted ? 1.4 : 1,
      ),
    );

    final card = Material(
      color: SyncognixColors.cardBg(context, highlighted: highlighted),
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                onTap?.call();
              },
              child: Padding(padding: padding, child: child),
            ),
    );
    return onTap == null
        ? card
        : SpringTapScale(pressedScale: 0.98, child: card);
  }
}

class SectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                eyebrow.toUpperCase(),
                style: TextStyle(
                  color: SyncognixColors.isDark(context)
                      ? SyncognixColors.primaryGreen
                      : SyncognixColors.brandTo,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontSize: 24),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(fontSize: 14.5),
          ),
        ],
      ],
    );
  }
}

class ResponsiveContent extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const ResponsiveContent({
    super.key,
    required this.child,
    this.maxWidth = 1120,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

class BackendConfigBanner extends StatelessWidget {
  final String featureName;
  const BackendConfigBanner({super.key, required this.featureName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SyncognixColors.warning.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: SyncognixColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline,
              color: SyncognixColors.warning, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$featureName is currently unavailable. Please verify your internet connection or contact support@syncognix.com.',
              style: TextStyle(
                color: SyncognixColors.textPrimary(context),
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SyncognixErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const SyncognixErrorCard({
    super.key,
    required this.message,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return SyncognixCard(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wifi_off_rounded,
                  color: SyncognixColors.warning, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    color: SyncognixColors.textPrimary(context),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
              ),
            ],
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            SyncognixOutlineButton(
              label: 'Try Again',
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}
