import 'package:app/data/connection/connection_credentials.dart';
import 'package:app/data/connection/salt_generator.dart';
import 'package:app/data/navidrome/navidrome_api_client.dart';
import 'package:app/domain/navidrome/api_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../connection/fake_http_adapter.dart';
import '../connection/fakes.dart';

const _credentials = ConnectionCredentials(
  serverUrl: 'https://music.example.com',
  username: 'alice',
  password: 'hunter2',
);

/// A successful `getAlbumList2` body carrying [albums].
Map<String, dynamic> albumList2Ok(List<Map<String, dynamic>> albums) => {
  'subsonic-response': {
    'status': 'ok',
    'version': '1.16.1',
    'albumList2': {'album': albums},
  },
};

/// A successful `getAlbum` body carrying the [album] object.
Map<String, dynamic> getAlbumOk(Map<String, dynamic> album) => {
  'subsonic-response': {'status': 'ok', 'version': '1.16.1', 'album': album},
};

/// Builds a client whose Dio uses [handler] as its transport, with an optional
/// pre-populated credential store and deterministic salt source.
({
  DioNavidromeApiClient client,
  FakeHttpClientAdapter adapter,
  InMemoryConnectionStore store,
})
_build(
  FakeHandler handler, {
  ConnectionCredentials? stored,
  SaltGenerator? salt,
}) {
  final adapter = FakeHttpClientAdapter(handler);
  final dio = Dio()..httpClientAdapter = adapter;
  final store = InMemoryConnectionStore(stored);
  final client = DioNavidromeApiClient(
    dio: dio,
    saltGenerator: salt ?? SequenceSaltGenerator(),
    store: store,
  );
  return (client: client, adapter: adapter, store: store);
}

void main() {
  group('ping', () {
    test('success returns null', () async {
      final built = _build((_) => jsonResponse(subsonicOk()));
      expect(await built.client.ping(_credentials), isNull);
    });

    group('Subsonic protocol errors map by code, not HTTP status', () {
      test('code 40 -> invalidCredentials', () async {
        final built = _build((_) => jsonResponse(subsonicError(40)));
        expect(
          await built.client.ping(_credentials),
          ApiFailure.invalidCredentials,
        );
      });

      test('code 41 -> unsupportedAuth', () async {
        final built = _build((_) => jsonResponse(subsonicError(41)));
        expect(
          await built.client.ping(_credentials),
          ApiFailure.unsupportedAuth,
        );
      });

      test('code 50 -> unauthorized', () async {
        final built = _build((_) => jsonResponse(subsonicError(50)));
        expect(await built.client.ping(_credentials), ApiFailure.unauthorized);
      });
    });

    group('transport failures', () {
      test('connectionError -> network', () async {
        final built = _build(
          (options) => throw DioException(
            requestOptions: options,
            type: DioExceptionType.connectionError,
          ),
        );
        expect(await built.client.ping(_credentials), ApiFailure.network);
      });

      test('receiveTimeout -> timeout', () async {
        final built = _build(
          (options) => throw DioException(
            requestOptions: options,
            type: DioExceptionType.receiveTimeout,
          ),
        );
        expect(await built.client.ping(_credentials), ApiFailure.timeout);
      });

      test('HTTP 401 -> unauthorized', () async {
        final built = _build(
          (options) => throw DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: options,
              statusCode: 401,
            ),
          ),
        );
        expect(await built.client.ping(_credentials), ApiFailure.unauthorized);
      });

      test('HTTP 403 -> unauthorized', () async {
        final built = _build(
          (options) => throw DioException(
            requestOptions: options,
            type: DioExceptionType.badResponse,
            response: Response<dynamic>(
              requestOptions: options,
              statusCode: 403,
            ),
          ),
        );
        expect(await built.client.ping(_credentials), ApiFailure.unauthorized);
      });
    });

    test('malformed body -> malformedResponse', () async {
      final built = _build((_) => jsonResponse({'unexpected': true}));
      expect(
        await built.client.ping(_credentials),
        ApiFailure.malformedResponse,
      );
    });
  });

  group('request contract (auth construction)', () {
    test('sends token and salt, never the password', () async {
      final built = _build((_) => jsonResponse(subsonicOk()));
      await built.client.ping(_credentials);

      final query = built.adapter.requests.single.uri.queryParameters;
      expect(query['u'], 'alice');
      expect(query['s'], isNotEmpty);
      expect(query['t'], isNotEmpty);
      expect(query['v'], '1.16.1');
      expect(query['c'], 'Lossara');
      expect(query['f'], 'json');
      expect(query.containsKey('p'), isFalse);
      expect(
        built.adapter.requests.single.uri.toString(),
        isNot(contains('hunter2')),
      );
    });

    test('uses a fresh salt on every request', () async {
      final salt = SequenceSaltGenerator();
      final built = _build((_) => jsonResponse(subsonicOk()), salt: salt);

      await built.client.ping(_credentials);
      await built.client.ping(_credentials);

      final first = built.adapter.requests[0].uri.queryParameters['s'];
      final second = built.adapter.requests[1].uri.queryParameters['s'];
      expect(first, isNot(equals(second)));
      expect(salt.issued, ['salt0', 'salt1']);
    });
  });

  group('getAlbumList2', () {
    test('maps a successful response to domain albums', () async {
      final built = _build(
        (_) => jsonResponse(
          albumList2Ok([
            {
              'id': 'al-1',
              'name': 'First',
              'artist': 'Someone',
              'artistId': 'ar-1',
              'coverArt': 'co-1',
              'songCount': 10,
              'year': 2020,
            },
            // Nullable server fields omitted — must still map.
            {'id': 'al-2', 'name': 'Second'},
          ]),
        ),
        stored: _credentials,
      );

      final albums = await built.client.getAlbumList2(type: 'newest');

      expect(albums, hasLength(2));
      expect(albums[0].id, 'al-1');
      expect(albums[0].name, 'First');
      expect(albums[0].artist, 'Someone');
      expect(albums[0].songCount, 10);
      expect(albums[0].year, 2020);
      expect(albums[1].id, 'al-2');
      expect(albums[1].artist, isNull);
      expect(albums[1].year, isNull);
    });

    test('preserves string ids without integer parsing', () async {
      final built = _build(
        (_) => jsonResponse(
          albumList2Ok([
            {'id': '0007', 'name': 'Zero-padded'},
          ]),
        ),
        stored: _credentials,
      );

      final albums = await built.client.getAlbumList2(type: 'newest');
      expect(albums.single.id, '0007');
    });

    test('authenticates with the stored credentials', () async {
      final built = _build(
        (_) => jsonResponse(albumList2Ok([])),
        stored: _credentials,
      );

      await built.client.getAlbumList2(type: 'newest', size: 5, offset: 10);

      final query = built.adapter.requests.single.uri.queryParameters;
      expect(query['u'], 'alice');
      expect(query['type'], 'newest');
      expect(query['size'], '5');
      expect(query['offset'], '10');
      expect(built.adapter.requests.single.uri.path, '/rest/getAlbumList2');
    });

    test('throws unauthorized when no credentials are stored', () async {
      final built = _build((_) => jsonResponse(albumList2Ok([])));

      await expectLater(
        built.client.getAlbumList2(type: 'newest'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.failure,
            'failure',
            ApiFailure.unauthorized,
          ),
        ),
      );
      // No request is issued without credentials.
      expect(built.adapter.requests, isEmpty);
    });

    test('maps a Subsonic protocol error to ApiException', () async {
      final built = _build(
        (_) => jsonResponse(subsonicError(50)),
        stored: _credentials,
      );

      await expectLater(
        built.client.getAlbumList2(type: 'newest'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.failure,
            'failure',
            ApiFailure.unauthorized,
          ),
        ),
      );
    });

    test('maps a malformed payload to ApiException', () async {
      final built = _build(
        (_) => jsonResponse(subsonicOk()), // ok status, no albumList2 payload
        stored: _credentials,
      );

      await expectLater(
        built.client.getAlbumList2(type: 'newest'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.failure,
            'failure',
            ApiFailure.malformedResponse,
          ),
        ),
      );
    });
  });

  group('getAlbum', () {
    test('maps a successful response to a domain album with tracks', () async {
      final built = _build(
        (_) => jsonResponse(
          getAlbumOk({
            'id': 'al-1',
            'name': 'Nightfall',
            'artist': 'Someone',
            'coverArt': 'co-1',
            'songCount': 2,
            'duration': 500,
            'year': 2021,
            'genre': 'Ambient',
            'song': [
              {
                'id': 's-1',
                'title': 'First',
                'track': 1,
                'duration': 247,
                'suffix': 'flac',
                'bitDepth': 24,
                'samplingRate': 96000,
              },
              // Nullable fields omitted — must still map.
              {'id': 's-2', 'title': 'Second'},
            ],
          }),
        ),
        stored: _credentials,
      );

      final detail = await built.client.getAlbum('al-1');

      expect(detail.album.id, 'al-1');
      expect(detail.album.name, 'Nightfall');
      expect(detail.album.genre, 'Ambient');
      expect(detail.album.durationSeconds, 500);
      expect(detail.songs, hasLength(2));
      expect(detail.songs[0].suffix, 'flac');
      expect(detail.songs[0].bitDepth, 24);
      expect(detail.songs[1].trackNumber, isNull);
    });

    test('sends the album id and hits the getAlbum path', () async {
      final built = _build(
        (_) =>
            jsonResponse(getAlbumOk({'id': 'al-1', 'name': 'X', 'song': []})),
        stored: _credentials,
      );

      await built.client.getAlbum('al-1');

      final request = built.adapter.requests.single;
      expect(request.uri.path, '/rest/getAlbum');
      expect(request.uri.queryParameters['id'], 'al-1');
    });

    test('throws unauthorized when no credentials are stored', () async {
      final built = _build((_) => jsonResponse(getAlbumOk({})));

      await expectLater(
        built.client.getAlbum('al-1'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.failure,
            'failure',
            ApiFailure.unauthorized,
          ),
        ),
      );
      expect(built.adapter.requests, isEmpty);
    });

    test('maps a not-found protocol error (code 70) to notFound', () async {
      final built = _build(
        (_) => jsonResponse(subsonicError(70)),
        stored: _credentials,
      );

      await expectLater(
        built.client.getAlbum('missing'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.failure,
            'failure',
            ApiFailure.notFound,
          ),
        ),
      );
    });

    test('maps a missing album payload to malformedResponse', () async {
      final built = _build(
        (_) => jsonResponse(subsonicOk()), // ok status, no album object
        stored: _credentials,
      );

      await expectLater(
        built.client.getAlbum('al-1'),
        throwsA(
          isA<ApiException>().having(
            (e) => e.failure,
            'failure',
            ApiFailure.malformedResponse,
          ),
        ),
      );
    });
  });
}
