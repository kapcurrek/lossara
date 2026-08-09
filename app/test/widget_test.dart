// Widget tests for the Lossara responsive navigation shell.
//
// Cover: theme/font, direct route addressability, active-destination changes
// from each navigation form, and the layout switch across all three
// breakpoint classes. Secure storage is stubbed with an in-memory fake so the
// shell tests never touch the real Keychain.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/app.dart';
import 'package:app/features/connection/connection_providers.dart';
import 'package:app/routing/app_router.dart';
import 'package:app/ui/screens/home_screen.dart';
import 'package:app/ui/screens/library_screen.dart';
import 'package:app/ui/screens/search_screen.dart';
import 'package:app/ui/screens/settings_screen.dart';

import 'connection/fakes.dart';

/// Sets a fixed logical viewport size for a test and restores it afterwards.
void _useLogicalSize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Pumps the app with an in-memory connection store so Settings never touches
/// real secure storage during shell/routing tests.
Future<void> _pumpApp(WidgetTester tester) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        connectionStoreProvider.overrideWithValue(InMemoryConnectionStore()),
      ],
      child: const LossaraApp(),
    ),
  );
}

void main() {
  // Reset the shared router to the initial location before each test so the
  // global GoRouter never leaks navigation state between tests.
  setUp(() => appRouter.go('/'));

  testWidgets('loads with dark mode and the Elms Sans font', (tester) async {
    await _pumpApp(tester);

    final MaterialApp app = tester.widget(find.byType(MaterialApp));
    final ThemeData theme = app.theme!;

    expect(theme.brightness, Brightness.dark);
    expect(theme.textTheme.bodyLarge?.fontFamily, 'ElmsSans');
  });

  testWidgets('each route is directly addressable through go_router', (
    tester,
  ) async {
    _useLogicalSize(tester, const Size(1200, 900));
    await _pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);

    appRouter.go('/search');
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);

    appRouter.go('/library');
    await tester.pumpAndSettle();
    expect(find.byType(LibraryScreen), findsOneWidget);

    appRouter.go('/settings');
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('compact: bottom nav changes the active destination', (
    tester,
  ) async {
    _useLogicalSize(tester, const Size(500, 900));
    await _pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Search'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SearchScreen), findsOneWidget);
  });

  testWidgets('medium: icon rail changes the active destination', (
    tester,
  ) async {
    _useLogicalSize(tester, const Size(800, 900));
    await _pumpApp(tester);
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.byIcon(Icons.library_music_outlined),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(LibraryScreen), findsOneWidget);
  });

  testWidgets('expanded: full sidebar changes the active destination', (
    tester,
  ) async {
    _useLogicalSize(tester, const Size(1200, 900));
    await _pumpApp(tester);
    await tester.pumpAndSettle();

    // The sidebar wordmark is unique to the expanded layout.
    expect(find.text('Lossara'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsScreen), findsOneWidget);
  });
}
