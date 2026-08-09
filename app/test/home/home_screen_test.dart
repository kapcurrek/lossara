import 'dart:async';

import 'package:app/data/navidrome/cover_art_uri_builder.dart';
import 'package:app/domain/library/album.dart';
import 'package:app/domain/navidrome/api_failure.dart';
import 'package:app/features/home/home_album.dart';
import 'package:app/features/home/home_controller.dart';
import 'package:app/ui/screens/home_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _testBuilder = CoverArtUriBuilder(
  serverUrl: 'https://navidrome.test',
  authQuery: {
    'u': 'tester',
    't': 'token',
    's': 'salt',
    'v': '1.16.1',
    'c': 'Lossara',
  },
);

List<HomeAlbum> _sampleAlbums({int count = 6, bool withCover = false}) => [
  for (var i = 0; i < count; i++)
    HomeAlbum(
      album: Album(id: '$i', name: 'Album $i', artist: 'Artist $i'),
      cover: withCover
          ? const CoverArtRef(builder: _testBuilder, coverArtId: 'c')
          : null,
    ),
];

Widget _harness(FutureOr<List<HomeAlbum>> Function(Ref ref) create) =>
    ProviderScope(
      overrides: [recentAlbumsProvider.overrideWith(create)],
      child: const MaterialApp(home: HomeScreen()),
    );

int _columnsOf(WidgetTester tester) {
  final grid = tester.widget<GridView>(
    find.descendant(
      of: find.byKey(const Key('home-grid')),
      matching: find.byType(GridView),
    ),
  );
  final delegate =
      grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
  return delegate.crossAxisCount;
}

void main() {
  testWidgets('shows the loading skeleton while albums load', (tester) async {
    await tester.pumpWidget(
      _harness((ref) => Completer<List<HomeAlbum>>().future),
    );
    await tester.pump();

    expect(find.byKey(const Key('home-loading')), findsOneWidget);
    expect(find.byKey(const Key('home-grid')), findsNothing);
  });

  testWidgets('shows an honest empty state for an empty library', (
    tester,
  ) async {
    await tester.pumpWidget(_harness((ref) async => const <HomeAlbum>[]));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-empty')), findsOneWidget);
    expect(find.text('No albums yet'), findsOneWidget);
  });

  testWidgets('renders the album grid on success', (tester) async {
    await tester.pumpWidget(_harness((ref) async => _sampleAlbums()));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-grid')), findsOneWidget);
    expect(find.text('Album 0'), findsOneWidget);
    expect(find.text('Artist 0'), findsOneWidget);
  });

  testWidgets('uses the design-system column count per breakpoint', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));

    Future<void> pumpAt(double width) async {
      await tester.binding.setSurfaceSize(Size(width, 900));
      await tester.pumpWidget(_harness((ref) async => _sampleAlbums()));
      await tester.pumpAndSettle();
    }

    await pumpAt(400);
    expect(_columnsOf(tester), 2);

    await pumpAt(800);
    expect(_columnsOf(tester), 4);

    await pumpAt(1200);
    expect(_columnsOf(tester), 6);
  });

  testWidgets('shows a recoverable error with a working retry', (tester) async {
    var shouldFail = true;
    await tester.pumpWidget(
      _harness((ref) async {
        if (shouldFail) throw const ApiException(ApiFailure.timeout);
        return _sampleAlbums();
      }),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-error')), findsOneWidget);
    expect(find.text('Try again'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.byKey(const Key('home-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-error')), findsNothing);
    expect(find.byKey(const Key('home-grid')), findsOneWidget);
  });

  testWidgets('requests disk-cached artwork with a secret-free cache key', (
    tester,
  ) async {
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.binding.setSurfaceSize(const Size(400, 900));
    await tester.pumpWidget(
      _harness((ref) async => _sampleAlbums(count: 2, withCover: true)),
    );
    await tester.pump();

    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage).first,
    );

    // Explicit, canonical cache key — no rotating token/salt/password.
    expect(image.cacheKey, 'https://navidrome.test:cover-art:c:home-512');
    // Memory decode is bounded at the fixed 512 px, not a layout-derived size.
    expect(image.memCacheWidth, 512);
    expect(image.memCacheHeight, 512);
    // A safe placeholder is wired for both loading and error, so a failed or
    // pending load never collapses the cell.
    expect(image.placeholder, isNotNull);
    expect(image.errorWidget, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('produces one canonical home-512 cache key at every breakpoint', (
    tester,
  ) async {
    addTearDown(() {
      tester.view.resetDevicePixelRatio();
      return tester.binding.setSurfaceSize(null);
    });

    Future<String> keyAt(double width, double dpr) async {
      tester.view.devicePixelRatio = dpr;
      await tester.binding.setSurfaceSize(Size(width, 900));
      await tester.pumpWidget(
        _harness((ref) async => _sampleAlbums(count: 2, withCover: true)),
      );
      await tester.pump();
      final image = tester.widget<CachedNetworkImage>(
        find.byType(CachedNetworkImage).first,
      );
      expect(image.memCacheWidth, 512);
      return image.cacheKey!;
    }

    // Vary both breakpoint (column count / cell width) and device density; the
    // canonical key must be invariant to all of it.
    final keys = <String>{
      await keyAt(400, 1.0), // compact
      await keyAt(400, 3.0), // compact, high-DPR device
      await keyAt(800, 1.0), // medium
      await keyAt(1200, 2.0), // expanded, retina
    };

    expect(keys, {'https://navidrome.test:cover-art:c:home-512'});
  });

  testWidgets('a missing cover renders the fallback without a network image', (
    tester,
  ) async {
    await tester.pumpWidget(_harness((ref) async => _sampleAlbums(count: 2)));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home-grid')), findsOneWidget);
    expect(find.byType(CachedNetworkImage), findsNothing);
    expect(find.byIcon(Icons.album_outlined), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
