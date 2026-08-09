import 'package:app/data/navidrome/navidrome_providers.dart';
import 'package:app/domain/library/album.dart';
import 'package:app/domain/library/album_detail.dart';
import 'package:app/domain/library/song.dart';
import 'package:app/domain/navidrome/api_failure.dart';
import 'package:app/features/library/album_detail_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../navidrome/fake_navidrome_api_client.dart';

AlbumDetail _detail({String coverArt = 'co-1'}) => AlbumDetail(
  album: Album(id: 'al-1', name: 'Nightfall', coverArt: coverArt),
  songs: const [Song(id: 's-1', title: 'First', trackNumber: 1)],
);

void main() {
  ProviderContainer containerWith(FakeNavidromeApiClient client) {
    final container = ProviderContainer(
      overrides: [navidromeApiClientProvider.overrideWithValue(client)],
    );
    addTearDown(container.dispose);
    // Keep the autoDispose family provider alive for the duration of the test.
    container.listen(
      albumDetailProvider('al-1'),
      (_, _) {},
      onError: (_, _) {},
      fireImmediately: true,
    );
    return container;
  }

  test(
    'requests the album by id and pairs it with a cover reference',
    () async {
      final client = FakeNavidromeApiClient()..album = _detail();
      final container = containerWith(client);

      final view = await container.read(albumDetailProvider('al-1').future);

      expect(client.lastAlbumId, 'al-1');
      expect(client.coverArtBuilderCount, 1);
      expect(view.detail.album.id, 'al-1');
      expect(view.detail.songs.single.title, 'First');
      expect(view.cover, isNotNull);
      final cover = view.cover!.resolveDetail();
      expect(cover.url.queryParameters['id'], 'co-1');
      expect(cover.url.queryParameters['size'], '1024');
    },
  );

  test('leaves artwork null when the album has no cover reference', () async {
    final client = FakeNavidromeApiClient()
      ..album = AlbumDetail(
        album: const Album(id: 'al-1', name: 'Nightfall'),
        songs: const [],
      );
    final container = containerWith(client);

    final view = await container.read(albumDetailProvider('al-1').future);
    expect(view.cover, isNull);
  });

  test('leaves artwork null when no connection is stored', () async {
    final client = FakeNavidromeApiClient()
      ..album = _detail()
      ..coverArt = null;
    final container = containerWith(client);

    final view = await container.read(albumDetailProvider('al-1').future);
    expect(view.cover, isNull);
  });

  test('surfaces an API failure as an error', () async {
    final client = FakeNavidromeApiClient()..albumFailure = ApiFailure.notFound;
    final container = containerWith(client);

    await pumpEventQueue();

    final value = container.read(albumDetailProvider('al-1'));
    expect(value.hasError, isTrue);
    expect(value.error, isA<ApiException>());
  });
}
