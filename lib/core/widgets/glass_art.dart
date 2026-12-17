import 'package:flutter/material.dart';
import '../theme/syncognix_theme.dart';

/// The same studio renders as the web catalog. Decode thumbnails at their
/// display size so scrolling through the list doesn't retain full-size images.
class GlassArt extends StatelessWidget {
  final String slug;
  final double size;
  const GlassArt(this.slug, {super.key, required this.size});
  @override
  Widget build(BuildContext context) {
    final pixels = (MediaQuery.devicePixelRatioOf(context) * size).ceil();
    return Image.asset(
      'assets/glass/$slug.webp',
      width: size,
      height: size,
      cacheWidth: pixels.clamp(1, slug.startsWith('studio-') ? 1000 : 640),
      fit: BoxFit.contain,
      excludeFromSemantics: true,
    );
  }
}

class GlassBanner extends StatelessWidget {
  final String slug;
  final double height;
  const GlassBanner(this.slug, {super.key, this.height = 188});
  @override
  Widget build(BuildContext context) {
    final dark = SyncognixColors.isDark(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: RadialGradient(
          center: const Alignment(.1, -.65),
          radius: 1.65,
          colors: dark
              ? const [Color(0xff27594f), Color(0xff122e2a), Color(0xff10201e)]
              : const [Color(0xfff4fffc), Color(0xffd8f0e7), Color(0xffc2e4db)],
        ),
      ),
      child: Center(
          child: TweenAnimationBuilder<double>(
        key: ValueKey(slug),
        tween: Tween(begin: reduced ? 1 : .88, end: 1),
        curve: Curves.easeOutQuart,
        duration: Duration(milliseconds: reduced ? 0 : 520),
        builder: (_, value, child) =>
            Transform.scale(scale: value, child: child),
        child: GlassArt(slug, size: height),
      )),
    );
  }
}

class StudioHeader extends StatelessWidget {
  final String slug, eyebrow, title, subtitle;
  const StudioHeader(
      {super.key,
      required this.slug,
      required this.eyebrow,
      required this.title,
      required this.subtitle});
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text =
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(eyebrow,
          style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Semantics(
          header: true,
          child: Text(title,
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.w700, letterSpacing: -.7))),
      const SizedBox(height: 8),
      Text(subtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
              height: 1.45, color: SyncognixColors.textSecondary(context))),
    ]);
    return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: LayoutBuilder(builder: (context, c) {
          if (c.maxWidth >= 580) {
            return Row(children: [
              Expanded(flex: 3, child: text),
              const SizedBox(width: 24),
              Expanded(flex: 2, child: GlassBanner(slug, height: 214))
            ]);
          }
          return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GlassBanner(slug, height: 164),
                const SizedBox(height: 20),
                text
              ]);
        }));
  }
}
