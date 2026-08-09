import 'package:app/data/navidrome/navidrome_providers.dart';
import 'package:app/domain/library/album.dart';
import 'package:app/domain/navidrome/api_failure.dart';
import 'package:app/features/home/home_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../navidrome/fake_navidrome_api_client.dart';

void main() {
  ProviderContainer containerWith(FakeNavidromeApiClient client) {
    final container = ProviderContainer(
      overrides: [navidromeApiClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    // Keep the autoDispose provider alive for the duration of the test so it is
    // not disposed mid-load before its result is read.
    container.listen(
      recentAlbumsProvider,
      (_, _) {},
      onError: (_, _) {},
      fireImmediately: true,
    );
    return container;
  }

  test('requests the newest albums and pairs each with a cover URL', () async {
    final client = FakeNavidromeApiClient(
      albums: const [
        Album(id: '1', name: 'First', artist: 'A', coverArt: 'c1'),
        Album(id: '2', name: 'Second', artist: 'B', coverArt: 'c2'),
      ],
    );
    final container = containerWith(client);

    final result = await container.read(recentAlbumsProvider.future);

    expect(client.lastType, 'newest');
    expect(client.coverArtBuilderCount, 1);
    expect(result.map((a) => a.album.id), ['1', '2']);
    expect(result.first.cover, isNotNull);
    final cover = result.first.cover!.resolveHome();
    expect(cover.url.queryParameters['id'], 'c1');
    expect(cover.url.queryParameters['size'], '512');
  });

  test('leaves artwork null when no cover reference is present', () async {
    final client = FakeNavidromeApiClient(
      albums: const [Album(id: '1', name: 'First')],
    );
    final container = containerWith(client);

    final result = await container.read(recentAlbumsProvider.future);

    expect(result.single.cover, isNull);
  });

  test('leaves artwork null when no connection is stored', () async {
    final client = FakeNavidromeApiClient(
      albums: const [Album(id: '1', name: 'First', coverArt: 'c1')],
    )..coverArt = null;
    final container = containerWith(client);

    final result = await container.read(recentAlbumsProvider.future);

    expect(result.single.cover, isNull);
  });

  test('returns an empty list for an empty library', () async {
    final container = containerWith(FakeNavidromeApiClient(albums: const []));

    final result = await container.read(recentAlbumsProvider.future);

    expect(result, isEmpty);
  });

  test('surfaces an API failure as an error', () async {
    final client = FakeNavidromeApiClient(albumListFailure: ApiFailure.network);
    final container = containerWith(client);

    await pumpEventQueue();

    final value = container.read(recentAlbumsProvider);
    expect(value.hasError, isTrue);
    expect(value.error, isA<ApiException>());
  });
}
