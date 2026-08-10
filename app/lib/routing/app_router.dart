import 'package:go_router/go_router.dart';

import '../features/connection/connection_screen.dart';
import '../shell/app_shell.dart';
import '../ui/screens/album_detail_screen.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/library_screen.dart';
import '../ui/screens/playback_poc_screen.dart';
import '../ui/screens/search_screen.dart';
import '../ui/screens/settings_screen.dart';

/// The single `GoRouter` instance for the Lossara app shell.
///
/// A [StatefulShellRoute.indexedStack] keeps one persistent shell around the
/// four top-level branches (Home, Search, Library, Settings) so navigation
/// swaps screen content without rebuilding the shell or losing branch state.
/// No route fetches data or touches Navidrome at this stage.
final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    // Full-screen connection setup, outside the persistent navigation shell.
    GoRoute(
      path: '/connect',
      builder: (context, state) => const ConnectionScreen(),
    ),
    // Developer-only playback proof-of-concept (§ 4.1). Not surfaced in the
    // navigation shell; reachable directly at /dev/playback-poc for smoke
    // testing the native macOS audio path.
    GoRoute(
      path: '/dev/playback-poc',
      builder: (context, state) => const PlaybackPocScreen(),
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
              routes: [
                // Album detail is nested in the Home branch so opening and
                // leaving it preserves the Home grid state underneath.
                GoRoute(
                  path: 'album/:id',
                  builder: (context, state) =>
                      AlbumDetailScreen(albumId: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/search',
              builder: (context, state) => const SearchScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/library',
              builder: (context, state) => const LibraryScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
