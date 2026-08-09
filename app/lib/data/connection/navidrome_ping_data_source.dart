// Named constructor parameters intentionally initialize private fields; Dart
// forbids named initializing formals (`this._client`), so an initializer list
// is the only option and `prefer_initializing_formals` is a false positive.
// ignore_for_file: prefer_initializing_formals

import '../../domain/connection/connection_failure.dart';
import '../../domain/navidrome/api_failure.dart';
import '../navidrome/navidrome_api_client.dart';
import 'connection_credentials.dart';

/// Verifies that a Navidrome server is reachable and the credentials are valid.
abstract interface class PingDataSource {
  /// Pings the server. Returns `null` on success, or the mapped
  /// [ConnectionFailure] describing why the attempt failed.
  Future<ConnectionFailure?> ping(ConnectionCredentials credentials);
}

/// Connection-setup adapter over [NavidromeApiClient].
///
/// It owns no HTTP or auth logic: request construction, token derivation, and
/// Subsonic/transport error classification all live in the API client. This
/// data source only translates the reusable [ApiFailure] vocabulary into the
/// connection UI's [ConnectionFailure], keeping the two concerns separate.
class NavidromePingDataSource implements PingDataSource {
  NavidromePingDataSource({required NavidromeApiClient client})
    : _client = client;

  final NavidromeApiClient _client;

  @override
  Future<ConnectionFailure?> ping(ConnectionCredentials credentials) async {
    final failure = await _client.ping(credentials);
    if (failure == null) return null;
    return _toConnectionFailure(failure);
  }

  ConnectionFailure _toConnectionFailure(ApiFailure failure) =>
      switch (failure) {
        ApiFailure.network => ConnectionFailure.unreachableHost,
        ApiFailure.timeout => ConnectionFailure.timeout,
        ApiFailure.unauthorized => ConnectionFailure.unauthorized,
        ApiFailure.invalidCredentials => ConnectionFailure.invalidCredentials,
        ApiFailure.unsupportedAuth => ConnectionFailure.unsupportedAuth,
        ApiFailure.malformedResponse => ConnectionFailure.malformedResponse,
        ApiFailure.notFound => ConnectionFailure.unknown,
        ApiFailure.unknown => ConnectionFailure.unknown,
      };
}
