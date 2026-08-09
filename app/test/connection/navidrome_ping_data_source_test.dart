import 'package:app/data/connection/connection_credentials.dart';
import 'package:app/data/connection/navidrome_ping_data_source.dart';
import 'package:app/domain/connection/connection_failure.dart';
import 'package:app/domain/navidrome/api_failure.dart';
import 'package:flutter_test/flutter_test.dart';

import '../navidrome/fake_navidrome_api_client.dart';

const _credentials = ConnectionCredentials(
  serverUrl: 'https://music.example.com',
  username: 'alice',
  password: 'hunter2',
);

/// Builds a ping data source over a fake client returning [pingFailure].
({NavidromePingDataSource dataSource, FakeNavidromeApiClient client}) _build(
  ApiFailure? pingFailure,
) {
  final client = FakeNavidromeApiClient(pingFailure: pingFailure);
  final dataSource = NavidromePingDataSource(client: client);
  return (dataSource: dataSource, client: client);
}

void main() {
  test('success (null) returns null', () async {
    final built = _build(null);
    expect(await built.dataSource.ping(_credentials), isNull);
  });

  group('maps ApiFailure to ConnectionFailure', () {
    final cases = <ApiFailure, ConnectionFailure>{
      ApiFailure.invalidCredentials: ConnectionFailure.invalidCredentials,
      ApiFailure.unsupportedAuth: ConnectionFailure.unsupportedAuth,
      ApiFailure.unauthorized: ConnectionFailure.unauthorized,
      ApiFailure.timeout: ConnectionFailure.timeout,
      ApiFailure.network: ConnectionFailure.unreachableHost,
      ApiFailure.malformedResponse: ConnectionFailure.malformedResponse,
      ApiFailure.notFound: ConnectionFailure.unknown,
      ApiFailure.unknown: ConnectionFailure.unknown,
    };

    cases.forEach((apiFailure, expected) {
      test('${apiFailure.name} -> ${expected.name}', () async {
        final built = _build(apiFailure);
        expect(await built.dataSource.ping(_credentials), expected);
      });
    });
  });

  test('delegates the same credentials to the client', () async {
    final built = _build(null);
    await built.dataSource.ping(_credentials);

    expect(built.client.pingCount, 1);
    expect(built.client.lastPingCredentials, same(_credentials));
  });
}
