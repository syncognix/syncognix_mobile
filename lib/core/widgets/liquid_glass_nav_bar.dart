import 'package:flutter/material.dart';

/// Both sizes share destination order and the same nested navigation stacks.
class LiquidGlassNavBar extends StatelessWidget {
  const LiquidGlassNavBar(
      {super.key,
      required this.currentIndex,
      required this.onTap,
      required this.rail});
  final int currentIndex;
  final ValueChanged<int> onTap;
  final bool rail;

  static const items = [
    ('Home', Icons.home_outlined, Icons.home_rounded),
    ('Services', Icons.grid_view_outlined, Icons.grid_view_rounded),
    ('Projects', Icons.work_outline_rounded, Icons.work_rounded),
    ('Support', Icons.support_agent_outlined, Icons.support_agent_rounded),
    ('Account', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (rail) {
      return NavigationRail(
        selectedIndex: currentIndex,
        onDestinationSelected: onTap,
        backgroundColor: colors.surface,
        indicatorColor: colors.primary.withValues(alpha: .16),
        selectedIconTheme: IconThemeData(color: colors.primary),
        labelType: NavigationRailLabelType.all,
        scrollable: true,
        groupAlignment: -0.6,
        destinations: [
          for (final item in items)
            NavigationRailDestination(
              icon: Tooltip(message: item.$1, child: Icon(item.$2)),
              selectedIcon: Icon(item.$3),
              label: Text(item.$1),
            )
        ],
      );
    }
    final compact = MediaQuery.sizeOf(context).height < 480 ||
        MediaQuery.sizeOf(context).width < 350;
    return NavigationBar(
      height: compact ? 62 : 74,
      animationDuration:
          reduced ? Duration.zero : const Duration(milliseconds: 245),
      labelBehavior: compact
          ? NavigationDestinationLabelBehavior.onlyShowSelected
          : NavigationDestinationLabelBehavior.alwaysShow,
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      indicatorColor: colors.primary.withValues(alpha: .16),
      destinations: [
        for (final item in items)
          NavigationDestination(
            tooltip: item.$1,
            icon: Icon(item.$2),
            selectedIcon: Icon(item.$3, color: colors.primary),
            label: item.$1,
          )
      ],
    );
  }
}
