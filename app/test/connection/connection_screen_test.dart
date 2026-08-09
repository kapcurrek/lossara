import 'package:app/app.dart';
import 'package:app/data/connection/connection_repository.dart';
import 'package:app/domain/connection/connection_failure.dart';
import 'package:app/domain/connection/connection_status.dart';
import 'package:app/features/connection/connection_providers.dart';
import 'package:app/features/home/home_album.dart';
import 'package:app/features/home/home_controller.dart';
import 'package:app/routing/app_router.dart';
import 'package:app/ui/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

/// Pumps the app at `/connect` with [repository] injected, on a desktop-sized
/// viewport so the layout is stable.
Future<void> _pumpConnectScreen(
  WidgetTester tester,
  FakeConnectionRepository repository,
) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        connectionRepositoryProvider.overrideWithValue(repository),
        // Home is reachable after a successful connect; stub its albums so the
        // route renders without a real network request.
        recentAlbumsProvider.overrideWith((ref) async => const <HomeAlbum>[]),
      ],
      child: const LossaraApp(),
    ),
  );
  appRouter.go('/connect');
  await tester.pumpAndSettle();
}

Future<void> _fillCredentials(WidgetTester tester, String url) async {
  await tester.enterText(find.byKey(const Key('connection-url-field')), url);
  await tester.enterText(
    find.byKey(const Key('connection-username-field')),
    'alice',
  );
  await tester.enterText(
    find.byKey(const Key('connection-password-field')),
    'hunter2',
  );
}

void main() {
  setUp(() => appRouter.go('/'));
  tearDown(() => appRouter.go('/'));

  testWidgets('invalid URL shows a message without contacting the server', (
    tester,
  ) async {
    final repository = FakeConnectionRepository(
      result: const ConnectSuccess(Connected(serverUrl: 'x', username: 'x')),
    );
    await _pumpConnectScreen(tester, repository);

    await _fillCredentials(tester, 'ftp://example.com');
    await tester.tap(find.text('Test connection'));
    await tester.pumpAndSettle();

    expect(find.text(ConnectionFailure.invalidUrl.userMessage), findsOneWidget);
    expect(repository.connectCount, 0);
  });

  testWidgets('failed connection shows the error and does not navigate', (
    tester,
  ) async {
    final repository = FakeConnectionRepository(
      result: const ConnectFailed(ConnectionFailure.invalidCredentials),
    );
    await _pumpConnectScreen(tester, repository);

    await _fillCredentials(tester, 'https://music.example.com');
    await tester.tap(find.text('Test connection'));
    await tester.pumpAndSettle();

    expect(
      find.text(ConnectionFailure.invalidCredentials.userMessage),
      findsOneWidget,
    );
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('remote http shows a blocking dialog that defaults to Cancel', (
    tester,
  ) async {
    final repository = FakeConnectionRepository(
      result: const ConnectSuccess(Connected(serverUrl: 'x', username: 'x')),
    );
    await _pumpConnectScreen(tester, repository);

    await _fillCredentials(tester, 'http://music.example.com');
    await tester.tap(find.text('Test connection'));
    await tester.pumpAndSettle();

    expect(find.text('Connect without encryption?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Connect without encryption?'), findsNothing);
    expect(repository.connectCount, 0);
  });

  testWidgets('successful connection routes to Home', (tester) async {
    final repository = FakeConnectionRepository(
      result: const ConnectSuccess(
        Connected(serverUrl: 'https://music.example.com', username: 'alice'),
      ),
    );
    await _pumpConnectScreen(tester, repository);

    await _fillCredentials(tester, 'https://music.example.com');
    await tester.tap(find.text('Test connection'));
    await tester.pumpAndSettle();

    expect(repository.connectCount, 1);
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
