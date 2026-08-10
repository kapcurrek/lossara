import 'package:app/data/navidrome/stream_uri_builder.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const builder = StreamUriBuilder(
    serverUrl: 'https://navidrome.test',
    authQuery: {
      'u': 'tester',
      't': 'token-abc',
      's': 'salt-xyz',
      'v': '1.16.1',
      'c': 'Lossara',
    },
  );

  group('StreamUriBuilder.resolve', () {
    test('targets the /rest/stream endpoint with the song id', () {
      final uri = builder.resolve('song-1');

      expect(uri.path, '/rest/stream');
      expect(uri.host, 'navidrome.test');
      expect(uri.queryParameters['id'], 'song-1');
    });

    test('carries the auth context but never a password', () {
      final uri = builder.resolve('song-1');

      expect(uri.queryParameters['u'], 'tester');
      expect(uri.queryParameters['t'], 'token-abc');
      expect(uri.queryParameters['s'], 'salt-xyz');
      expect(uri.queryParameters['v'], '1.16.1');
      expect(uri.queryParameters['c'], 'Lossara');
      expect(uri.toString(), isNot(contains('password')));
    });

    test(
      'adds no transcoding parameters, so the server serves the original',
      () {
        final uri = builder.resolve('song-1');

        expect(uri.queryParameters.containsKey('maxBitRate'), isFalse);
        expect(uri.queryParameters.containsKey('format'), isFalse);
      },
    );

    test('encodes an untrusted id rather than concatenating it', () {
      final uri = builder.resolve('a b&c=d');

      expect(uri.queryParameters['id'], 'a b&c=d');
      expect(uri.queryParameters.length, 6);
    });
  });
}
