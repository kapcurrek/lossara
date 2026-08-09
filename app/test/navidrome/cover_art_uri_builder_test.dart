import 'package:app/data/navidrome/cover_art_uri_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const builder = CoverArtUriBuilder(
    serverUrl: 'https://navidrome.test',
    authQuery: {
      'u': 'tester',
      't': 'token',
      's': 'salt',
      'v': '1.16.1',
      'c': 'Lossara',
    },
  );

  test(
    'requests the home variant at size 512 with the auth context and id',
    () {
      final uri = builder.resolve('cover-1', CoverArtVariant.home).url;

      expect(uri.path, '/rest/getCoverArt');
      expect(uri.queryParameters['u'], 'tester');
      expect(uri.queryParameters['t'], 'token');
      expect(uri.queryParameters['s'], 'salt');
      expect(uri.queryParameters['id'], 'cover-1');
      expect(uri.queryParameters['size'], '512');
    },
  );

  test('never includes the password or f=json for the binary endpoint', () {
    final uri = builder.resolve('cover-1', CoverArtVariant.home).url;

    expect(uri.queryParameters.containsKey('f'), isFalse);
    expect(uri.query.contains('password'), isFalse);
  });

  test('encodes ids that contain URL-unsafe characters', () {
    final uri = builder.resolve('a b/c', CoverArtVariant.home).url;

    // Round-trips back to the original id, and the raw query encodes the
    // unsafe slash (spaces encode as '+' in a query component).
    expect(uri.queryParameters['id'], 'a b/c');
    expect(uri.query.contains('%2F'), isTrue);
    expect(uri.query.contains('a+b%2Fc'), isTrue);
  });

  test('requests the detail variant at size 1024 with its own cache key', () {
    final image = builder.resolve('cover-1', CoverArtVariant.detail);

    expect(image.url.queryParameters['id'], 'cover-1');
    expect(image.url.queryParameters['size'], '1024');
    expect(
      image.cacheKey,
      'https://navidrome.test:cover-art:cover-1:detail-1024',
    );
  });

  test('home and detail renditions never share a cache key', () {
    final home = builder.resolve('cover-1', CoverArtVariant.home);
    final detail = builder.resolve('cover-1', CoverArtVariant.detail);

    expect(home.cacheKey, isNot(detail.cacheKey));
  });

  test('builds the exact canonical home cache key', () {
    final image = builder.resolve('cover-1', CoverArtVariant.home);

    expect(image.cacheKey, 'https://navidrome.test:cover-art:cover-1:home-512');
  });

  test('cache key never contains a secret, the url, or a live pixel size', () {
    final image = builder.resolve('cover-1', CoverArtVariant.home);

    expect(image.cacheKey.contains('token'), isFalse);
    expect(image.cacheKey.contains('salt'), isFalse);
    expect(image.cacheKey.contains('password'), isFalse);
    expect(image.cacheKey.contains('/rest/getCoverArt'), isFalse);
    // Only the fixed label may appear — never a calculated width/DPR size.
    expect(image.cacheKey.contains('512'), isTrue);
    expect(image.cacheKey.endsWith('home-512'), isTrue);
  });

  test('cache key is identical across salt/token rotation', () {
    const rotated = CoverArtUriBuilder(
      serverUrl: 'https://navidrome.test',
      authQuery: {
        'u': 'tester',
        't': 'a-different-token',
        's': 'a-different-salt',
        'v': '1.16.1',
        'c': 'Lossara',
      },
    );

    // Same (server, id, variant) but a freshly rotated auth context: the URL's
    // token differs while the cache key stays put — so the disk lookup never
    // misses just because the token rotated.
    final first = builder.resolve('cover-1', CoverArtVariant.home);
    final second = rotated.resolve('cover-1', CoverArtVariant.home);

    expect(
      second.url.queryParameters['t'],
      isNot(first.url.queryParameters['t']),
    );
    expect(second.cacheKey, first.cacheKey);
  });
}
