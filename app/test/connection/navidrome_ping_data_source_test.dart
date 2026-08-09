import 'package:app/data/connection/connection_credentials.dart';
import 'package:app/data/connection/navidrome_ping_data_source.dart';
import 'package:app/domain/connection/connection_failure.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_http_adapter.dart';
import 'fakes.dart';

const _credentials = ConnectionCredentials(
  serverUrl: 'https://music.example.com',
  username: 'alice',
  password: 'hunter2',
);

/// Builds a data source whose Dio uses [handler] as its transport.
({NavidromePingDataSource dataSource, FakeHttpClientAdapter adapter}) _build(
  FakeHandler handler, {
  SequenceSaltGenerator? salt,
}) {
  final adapter = FakeHttpClientAdapter(handler);
  final dio = Dio()..httpClientAdapter = adapter;
  final dataSource = NavidromePingDataSource(
    dio: dio,
    saltGenerator: salt ?? SequenceSaltGenerator(),
  );
  return (dataSource: dataSource, adapter: adapter);
}

void main() {
  test('success returns null', () async {
    final built = _build((_) => jsonResponse(subsonicOk()));
    expect(await built.dataSource.ping(_credentials), isNull);
  });

  group('Subsonic protocol errors map by code, not HTTP status', () {
    test('code 40 -> invalidCredentials', () async {
      final built = _build((_) => jsonResponse(subsonicError(40)));
      expect(
        await built.dataSource.ping(_credentials),
        ConnectionFailure.invalidCredentials,
      );
    });

    test('code 41 -> unsupportedAuth', () async {
      final built = _build((_) => jsonResponse(subsonicError(41)));
      expect(
        await built.dataSource.ping(_credentials),
        ConnectionFailure.unsupportedAuth,
      );
    });

    test('code 50 -> unauthorized', () async {
      final built = _build((_) => jsonResponse(subsonicError(50)));
      expect(
        await built.dataSource.ping(_credentials),
        ConnectionFailure.unauthorized,
      );
    });
  });

  group('transport failures', () {
    test('connectionError -> unreachableHost', () async {
      final built = _build(
        (options) => throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
        ),
      );
      expect(
        await built.dataSource.ping(_credentials),
        ConnectionFailure.unreachableHost,
      );
    });

    test('receiveTimeout -> timeout', () async {
      final built = _build(
        (options) => throw DioException(
          requestOptions: options,
          type: DioExceptionType.receiveTimeout,
        ),
      );
      expect(
        await built.dataSource.ping(_credentials),
        ConnectionFailure.timeout,
      );
    });

    test('HTTP 401 -> unauthorized', () async {
      final built = _build((_) => jsonResponse(subsonicOk(), statusCode: 401));
      expect(
        await built.dataSource.ping(_credentials),
        ConnectionFailure.unauthorized,
      );
    });

    test('HTTP 403 -> unauthorized', () async {
      final built = _build((_) => jsonResponse(subsonicOk(), statusCode: 403));
      expect(
        await built.dataSource.ping(_credentials),
        ConnectionFailure.unauthorized,
      );
    });
  });

  test('malformed body -> malformedResponse', () async {
    final built = _build((_) => jsonResponse({'unexpected': true}));
    expect(
      await built.dataSource.ping(_credentials),
      ConnectionFailure.malformedResponse,
    );
  });

  group('request contract', () {
    test('sends token and salt, never the password', () async {
      final built = _build((_) => jsonResponse(subsonicOk()));
      await built.dataSource.ping(_credentials);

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

      await built.dataSource.ping(_credentials);
      await built.dataSource.ping(_credentials);

      final first = built.adapter.requests[0].uri.queryParameters['s'];
      final second = built.adapter.requests[1].uri.queryParameters['s'];
      expect(first, isNot(equals(second)));
      expect(salt.issued, ['salt0', 'salt1']);
    });
  });
}
