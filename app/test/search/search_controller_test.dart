import 'dart:async';

import 'package:app/data/navidrome/navidrome_providers.dart';
import 'package:app/domain/library/album.dart';
import 'package:app/domain/library/artist.dart';
import 'package:app/domain/library/search_results.dart';
import 'package:app/domain/library/song.dart';
import 'package:app/domain/navidrome/api_failure.dart';
import 'package:app/features/search/search_controller.dart';
import 'package:app/features/search/search_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../navidrome/fake_navidrome_api_client.dart';

SearchResults _results({
  List<Artist> artists = const [],
  List<Album> albums = const [],
  List<Song> songs = const [],
}) => SearchResults(artists: artists, albums: albums, songs: songs);

void main() {
  /// Builds a container wired to [client], with debounce collapsed to zero so
  /// timers fire on the next event-loop turn (flushed by `pumpEventQueue`).
  ProviderContainer containerWith(FakeNavidromeApiClient client) {
    final container = ProviderContainer(
      overrides: [
        navidromeApiClientProvider.overrideWithValue(client),
        searchDebounceProvider.overrideWithValue(Duration.zero),
      ],
    );
    addTearDown(container.dispose);
    // Keep the autoDispose notifier alive for the test's duration.
    container.listen(
      searchControllerProvider,
      (_, _) {},
      fireImmediately: true,
    );
    return container;
  }

  SearchController controllerOf(ProviderContainer c) =>
      c.read(searchControllerProvider.notifier);
  SearchState stateOf(ProviderContainer c) => c.read(searchControllerProvider);

  test('starts empty', () {
    final container = containerWith(FakeNavidromeApiClient());
    expect(stateOf(container), isA<SearchEmpty>());
  });

  test('whitespace-only input sends no request and stays empty', () async {
    final client = FakeNavidromeApiClient();
    final container = containerWith(client);

    controllerOf(container).onQueryChanged('   ');
    await pumpEventQueue();

    expect(client.searchCount, 0);
    expect(stateOf(container), isA<SearchEmpty>());
  });

  test('a query transitions empty -> loading -> loaded', () async {
    final client = FakeNavidromeApiClient()
      ..searchResults = _results(
        albums: const [Album(id: '1', name: 'Kind of Blue', artist: 'Miles')],
      );
    final container = containerWith(client);

    controllerOf(container).onQueryChanged('blue');
    // Loading is shown immediately, before the debounce fires.
    expect(stateOf(container), isA<SearchLoading>());

    await pumpEventQueue();

    expect(client.lastQuery, 'blue');
    final state = stateOf(container);
    expect(state, isA<SearchLoaded>());
    expect((state as SearchLoaded).results.albums.single.album.id, '1');
  });

  test('a successful but empty result becomes noResults', () async {
    final client = FakeNavidromeApiClient()..searchResults = _results();
    final container = containerWith(client);

    controllerOf(container).onQueryChanged('nothing');
    await pumpEventQueue();

    expect(stateOf(container), isA<SearchNoResults>());
  });

  test('an API failure becomes a failure state', () async {
    final client = FakeNavidromeApiClient()..searchFailure = ApiFailure.network;
    final container = containerWith(client);

    controllerOf(container).onQueryChanged('anything');
    await pumpEventQueue();

    final state = stateOf(container);
    expect(state, isA<SearchFailure>());
    expect((state as SearchFailure).failure, ApiFailure.network);
  });

  test(
    'rapid typing debounces to a single request for the final query',
    () async {
      final client = FakeNavidromeApiClient()
        ..searchResults = _results(
          albums: const [Album(id: '1', name: 'A')],
        );
      final container = containerWith(client);
      final controller = controllerOf(container);

      controller.onQueryChanged('a');
      controller.onQueryChanged('ab');
      controller.onQueryChanged('abc');
      await pumpEventQueue();

      expect(client.searchCount, 1);
      expect(client.lastQuery, 'abc');
    },
  );

  test(
    'clearing the query cancels an in-flight request and returns to empty',
    () async {
      final completer = Completer<SearchResults>();
      final client = FakeNavidromeApiClient()
        ..onSearch = ((_) => completer.future);
      final container = containerWith(client);
      final controller = controllerOf(container);

      controller.onQueryChanged('jazz');
      await pumpEventQueue(); // request in flight, awaiting the completer

      controller.onQueryChanged('');
      expect(stateOf(container), isA<SearchEmpty>());

      // The late response for the cleared query must not overwrite empty.
      completer.complete(
        _results(
          albums: const [Album(id: '1', name: 'Late')],
        ),
      );
      await pumpEventQueue();

      expect(stateOf(container), isA<SearchEmpty>());
    },
  );

  test('a stale response never overwrites the newer query result', () async {
    final first = Completer<SearchResults>();
    final second = Completer<SearchResults>();
    final client = FakeNavidromeApiClient()
      ..onSearch = ((query) => query == 'old' ? first.future : second.future);
    final container = containerWith(client);
    final controller = controllerOf(container);

    controller.onQueryChanged('old');
    await pumpEventQueue(); // _run('old') started, awaiting `first`

    controller.onQueryChanged('new');
    await pumpEventQueue(); // _run('new') started, awaiting `second`

    // Newer query resolves first.
    second.complete(
      _results(
        albums: const [Album(id: 'new', name: 'New')],
      ),
    );
    await pumpEventQueue();
    expect(
      (stateOf(container) as SearchLoaded).results.albums.single.album.id,
      'new',
    );

    // Older query resolves late and must be discarded.
    first.complete(
      _results(
        albums: const [Album(id: 'old', name: 'Old')],
      ),
    );
    await pumpEventQueue();
    expect(
      (stateOf(container) as SearchLoaded).results.albums.single.album.id,
      'new',
    );
  });

  test('retry re-runs the current query after a failure', () async {
    final client = FakeNavidromeApiClient()..searchFailure = ApiFailure.timeout;
    final container = containerWith(client);
    final controller = controllerOf(container);

    controller.onQueryChanged('miles');
    await pumpEventQueue();
    expect(stateOf(container), isA<SearchFailure>());

    // Server recovers; retry should succeed without re-typing.
    client
      ..searchFailure = null
      ..searchResults = _results(
        albums: const [Album(id: '1', name: 'A')],
      );
    controller.retry();
    await pumpEventQueue();

    expect(client.searchCount, 2);
    expect(client.lastQuery, 'miles');
    expect(stateOf(container), isA<SearchLoaded>());
  });
}
