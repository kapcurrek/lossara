import 'package:flutter/widgets.dart';

/// A single top-level navigation destination in the app shell.
///
/// One shared list drives every navigation form (bottom bar, icon rail,
/// full sidebar) so the shell is never forked into per-device widget trees.
@immutable
class NavDestination {
  const NavDestination({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    required this.route,
  });

  /// Human-readable label, shown in the sidebar and bottom bar.
  final String label;

  /// Icon for the inactive state.
  final IconData icon;

  /// Icon for the active/selected state.
  final IconData selectedIcon;

  /// The `go_router` path this destination navigates to.
  final String route;
}
