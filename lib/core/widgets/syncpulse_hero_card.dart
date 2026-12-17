import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/syncognix_theme.dart';
import 'glass_art.dart';
import 'syncognix_widgets.dart';

class SyncPulseHeroCard extends StatelessWidget {
  const SyncPulseHeroCard({super.key, required this.onLaunchSyncPulse});
  final VoidCallback onLaunchSyncPulse;

  @override
  Widget build(BuildContext context) {
    final dark = SyncognixColors.isDark(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    return LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= 630;
      final small = MediaQuery.sizeOf(context).height < 700;
      final size = wide
          ? (box.maxWidth * .39).clamp(212.0, 324.0)
          : small
              ? 146.0
              : 190.0;
      final art = TweenAnimationBuilder<double>(
        tween: Tween(begin: reduced ? 1 : .84, end: 1),
        curve: Curves.easeOutQuart,
        duration: Duration(milliseconds: reduced ? 0 : 720),
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: GlassArt('studio-mark', size: size),
      );
      final copy = Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
              header: true,
              child: Text.rich(
                  TextSpan(children: [
                    const TextSpan(text: 'Your next move.\n'),
                    TextSpan(
                        text: 'Made real.',
                        style: TextStyle(
                            color: dark
                                ? const Color(0xff94edc6)
                                : const Color(0xff106447))),
                  ]),
                  style: Theme.of(context).textTheme.displayMedium?.copyWith(
                      fontSize:
                          wide ? 42 : (box.maxWidth * .098).clamp(26.0, 41.0),
                      fontWeight: FontWeight.w700,
                      letterSpacing: -1.55,
                      height: 1.06))),
          const SizedBox(height: 12),
          Text(
              'From a first website to custom software. Explore what’s included and see prices up front.',
              style: TextStyle(
                  color: SyncognixColors.textSecondary(context),
                  height: 1.42,
                  fontSize: 15)),
          const SizedBox(height: 20),
          Wrap(
              spacing: 10,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SyncognixPrimaryButton(
                    label: 'Start a project',
                    icon: Icons.north_east_rounded,
                    onPressed: () => context.push('/start')),
                TextButton(
                    onPressed: onLaunchSyncPulse,
                    child: const Text('Ask SyncPulse')),
              ]),
        ],
      );
      return Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center:
                wide ? const Alignment(.63, -.2) : const Alignment(.14, -.66),
            radius: wide ? 0.63 : 0.9,
            colors: dark
                ? const [
                    Color(0xff235248),
                    Color(0xff122822),
                    SyncognixColors.background
                  ]
                : const [
                    Color(0xffbbebdc),
                    Color(0xffe4f5ee),
                    SyncognixColors.lightBackground
                  ],
          ),
        ),
        padding: EdgeInsets.fromLTRB(
            wide ? 32 : 20, wide ? 26 : 0, wide ? 32 : 20, 20),
        child: wide
            ? Row(children: [Expanded(child: copy), art])
            : Column(children: [art, copy]),
      );
    });
  }
}
