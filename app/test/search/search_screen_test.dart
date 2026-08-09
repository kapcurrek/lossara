import 'dart:async';

import 'package:app/data/navidrome/navidrome_providers.dart';
import 'package:app/domain/library/album.dart';
import 'package:app/domain/library/artist.dart';
import 'package:app/domain/library/search_results.dart';
import 'package:app/domain/library/song.dart';
import 'package:app/domain/navidrome/api_failure.dart';
import 'package:app/features/search/search_controller.dart';
import 'package:app/ui/screens/search_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../navidrome/fake_navidrome_api_client.dart';

Widget _harness(FakeNavidromeApiClient client) => ProviderScope(
  overrides: [
    navidromeApiClientProvider.overrideWithValue(client),
    searchDebounceProvider.overrideWithValue(Duration.zero),
  ],
  child: const MaterialApp(home: SearchScreen()),
);

void main() {
  testWidgets('shows the empty-query prompt before any input', (tester) async {
    await tester.pumpWidget(_harness(FakeNavidromeApiClient()));
    await tester.pump();

    expect(find.byKey(const Key('search-empty')), findsOneWidget);
  });

  testWidgets('shows the loading state while a query is in flight', (
    tester,
  ) async {
    final completer = Completer<SearchResults>();
    final client = FakeNavidromeApiClient()
      ..onSearch = ((_) => completer.future);
    await tester.pumpWidget(_harness(client));
    await tester.pump();

    await tester.enterText(find.byKey(const Key('search-field')), 'blue');
    await tester.pump(); // fire the zero debounce, request now in flight

    expect(find.byKey(const Key('search-loading')), findsOneWidget);

    // Settle the request so no timers/animations outlive the test.
    completer.complete(SearchResults.empty);
    await tester.pumpAndSettle();
  });

  testWidgets('renders grouped sections and a tappable album row', (
    tester,
  ) async {
    final client = FakeNavidromeApiClient()
      ..searchResults = const SearchResults(
        artists: [Artist(id: 'a1', name: 'Miles Davis')],
        albums: [Album(id: 'al1', name: 'Kind of Blue', artist: 'Miles Davis')],
        songs: [
          Song(
            id: 's1',
            title: 'So What',
            artist: 'The Miles Davis Quintet',
            coverArt: 'sc1',
            channelCount: 6,
            suffix: 'flac',
            bitDepth: 24,
            samplingRate: 96000,
          ),
        ],
      );
    await tester.pumpWidget(_harness(client));
    await tester.pump();

    await tester.enterText(find.byKey(const Key('search-field')), 'miles');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('search-results')), findsOneWidget);
    expect(find.text('Artists'), findsOneWidget);
    expect(find.text('Albums'), findsOneWidget);
    expect(find.text('Tracks'), findsOneWidget);
    expect(find.text('Kind of Blue'), findsOneWidget);
    expect(find.text('So What'), findsOneWidget);
    // The track row shows the artist (not a duration), a surround badge inline
    // beside the title, and a source-format tag on the right.
    expect(find.text('The Miles Davis Quintet'), findsOneWidget);
    expect(find.text('5.1'), findsOneWidget);
    expect(find.text('FLAC · 24/96'), findsOneWidget);
    // The album result is the navigable row.
    expect(find.byKey(const Key('search-album-al1')), findsOneWidget);

    // Thumbnails request the compact 256 px `search-256` rendition.
    final image = tester.widget<CachedNetworkImage>(
      find.byType(CachedNetworkImage).first,
    );
    expect(image.cacheKey, endsWith(':search-256'));
    expect(image.memCacheWidth, 256);
  });

  testWidgets('shows an honest no-results state', (tester) async {
    final client = FakeNavidromeApiClient()
      ..searchResults = SearchResults.empty;
    await tester.pumpWidget(_harness(client));
    await tester.pump();

    await tester.enterText(find.byKey(const Key('search-field')), 'zzzzz');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('search-no-results')), findsOneWidget);
  });

  testWidgets('shows a recoverable error with a working retry', (tester) async {
    final client = FakeNavidromeApiClient()..searchFailure = ApiFailure.network;
    await tester.pumpWidget(_harness(client));
    await tester.pump();

    await tester.enterText(find.byKey(const Key('search-field')), 'miles');
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('search-error')), findsOneWidget);

    client
      ..searchFailure = null
      ..searchResults = const SearchResults(
        artists: [],
        albums: [Album(id: 'al1', name: 'Kind of Blue')],
        songs: [],
      );
    await tester.tap(find.byKey(const Key('search-retry')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('search-error')), findsNothing);
    expect(find.byKey(const Key('search-results')), findsOneWidget);
  });
}
