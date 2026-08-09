// Named constructor parameters intentionally initialize private fields; Dart
// forbids named initializing formals (`this._store`), so an initializer list is
// the only option and `prefer_initializing_formals` is a false positive here.
// ignore_for_file: prefer_initializing_formals

import '../../domain/connection/connection_failure.dart';
import '../../domain/connection/connection_status.dart';
import 'connection_credentials.dart';
import 'connection_secure_store.dart';
import 'navidrome_ping_data_source.dart';

/// Outcome of a [ConnectionRepository.connect] attempt.
sealed class ConnectResult {
  const ConnectResult();
}

/// The server was reached, credentials verified, and persisted.
final class ConnectSuccess extends ConnectResult {
  const ConnectSuccess(this.status);
  final Connected status;
}

/// The attempt failed; nothing was persisted.
final class ConnectFailed extends ConnectResult {
  const ConnectFailed(this.failure);
  final ConnectionFailure failure;
}

/// Coordinates connection setup: verify first, persist only on success.
///
/// This is the sole owner of the "test then save" rule (§ 2.1): credentials
/// reach secure storage only after a successful ping, so a partially valid
/// connection is never treated as authenticated.
class ConnectionRepository {
  ConnectionRepository({
    required PingDataSource pingDataSource,
    required ConnectionStore store,
  }) : _pingDataSource = pingDataSource,
       _store = store;

  final PingDataSource _pingDataSource;
  final ConnectionStore _store;

  /// Loads any previously saved connection without touching the network.
  Future<ConnectionStatus> loadSaved() async {
    final saved = await _store.read();
    if (saved == null) return const Disconnected();
    return Connected(serverUrl: saved.serverUrl, username: saved.username);
  }

  /// Verifies [credentials] against the server and persists them on success.
  Future<ConnectResult> connect(ConnectionCredentials credentials) async {
    final failure = await _pingDataSource.ping(credentials);
    if (failure != null) return ConnectFailed(failure);

    await _store.write(credentials);
    return ConnectSuccess(
      Connected(
        serverUrl: credentials.serverUrl,
        username: credentials.username,
      ),
    );
  }

  /// Removes all stored credentials, returning to the disconnected state.
  Future<void> disconnect() => _store.clear();
}
