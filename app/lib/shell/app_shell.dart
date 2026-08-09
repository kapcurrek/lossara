import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/theme.dart';
import 'breakpoint.dart';
import 'nav_destination.dart';

/// Top-level navigation destinations, in display order.
///
/// One shared list drives all three navigation forms so the shell is never
/// forked into separate mobile/desktop widget trees.
const List<NavDestination> kNavDestinations = <NavDestination>[
  NavDestination(
    label: 'Home',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home,
    route: '/',
  ),
  NavDestination(
    label: 'Search',
    icon: Icons.search_outlined,
    selectedIcon: Icons.search,
    route: '/search',
  ),
  NavDestination(
    label: 'Library',
    icon: Icons.library_music_outlined,
    selectedIcon: Icons.library_music,
    route: '/library',
  ),
  NavDestination(
    label: 'Settings',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings,
    route: '/settings',
  ),
];

/// Persistent responsive shell wrapping every product screen.
///
/// Renders one of three navigation forms based on the available width — bottom
/// bar (compact), icon rail (medium), full sidebar (expanded) — while the
/// [navigationShell] keeps each branch's state across navigation.
class AppShell extends StatelessWidget {
  const AppShell({required this.navigationShell, super.key});

  /// The stateful shell provided by `StatefulShellRoute.indexedStack`.
  final StatefulNavigationShell navigationShell;

  void _onDestinationSelected(int index) {
    // Tapping the active branch again returns it to its initial location.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final breakpoint = Breakpoint.fromWidth(constraints.maxWidth);
        final selectedIndex = navigationShell.currentIndex;

        switch (breakpoint) {
          case Breakpoint.compact:
            return Scaffold(
              backgroundColor: AppColors.bgPrimary,
              body: navigationShell,
              bottomNavigationBar: _BottomNav(
                selectedIndex: selectedIndex,
                onDestinationSelected: _onDestinationSelected,
              ),
            );
          case Breakpoint.medium:
            return Scaffold(
              backgroundColor: AppColors.bgPrimary,
              body: Row(
                children: [
                  _IconRail(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: _onDestinationSelected,
                  ),
                  Expanded(child: navigationShell),
                ],
              ),
            );
          case Breakpoint.expanded:
            return Scaffold(
              backgroundColor: AppColors.bgPrimary,
              body: Row(
                children: [
                  _Sidebar(
                    selectedIndex: selectedIndex,
                    onDestinationSelected: _onDestinationSelected,
                  ),
                  Expanded(child: navigationShell),
                ],
              ),
            );
        }
      },
    );
  }
}

/// Compact bottom navigation bar. Active icon in `accent.primary`.
class _BottomNav extends StatelessWidget {
  const _BottomNav({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      backgroundColor: AppColors.bgElevated,
      indicatorColor: AppColors.surfaceCardHover,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      destinations: [
        for (final destination in kNavDestinations)
          NavigationDestination(
            icon: Icon(destination.icon, color: AppColors.textSecondary),
            selectedIcon: Icon(
              destination.selectedIcon,
              color: AppColors.accentPrimary,
            ),
            label: destination.label,
          ),
      ],
    );
  }
}

/// Medium compact icon navigation rail. Active icon in `accent.primary`.
class _IconRail extends StatelessWidget {
  const _IconRail({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      backgroundColor: AppColors.bgElevated,
      selectedIndex: selectedIndex,
      onDestinationSelected: onDestinationSelected,
      labelType: NavigationRailLabelType.none,
      indicatorColor: AppColors.surfaceCardHover,
      selectedIconTheme: const IconThemeData(color: AppColors.accentPrimary),
      unselectedIconTheme: const IconThemeData(color: AppColors.textSecondary),
      destinations: [
        for (final destination in kNavDestinations)
          NavigationRailDestination(
            icon: Icon(destination.icon),
            selectedIcon: Icon(destination.selectedIcon),
            label: Text(destination.label),
          ),
      ],
    );
  }
}

/// Expanded persistent full sidebar. Active item shows `accent.primary` text
/// with a 2px left accent bar, per the design system.
class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  static const double _width = 240;

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: _width,
      color: AppColors.bgElevated,
      child: SafeArea(
        right: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.sm,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Text('Lossara', style: AppTypography.h2),
              ),
              for (var i = 0; i < kNavDestinations.length; i++)
                _SidebarItem(
                  destination: kNavDestinations[i],
                  selected: i == selectedIndex,
                  onTap: () => onDestinationSelected(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A single row in the expanded sidebar.
class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color contentColor = selected
        ? AppColors.accentPrimary
        : AppColors.textSecondary;

    return InkWell(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppDurations.micro,
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: selected ? AppColors.accentPrimary : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Icon(
              selected ? destination.selectedIcon : destination.icon,
              color: contentColor,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              destination.label,
              style: AppTypography.body.copyWith(color: contentColor),
            ),
          ],
        ),
      ),
    );
  }
}
