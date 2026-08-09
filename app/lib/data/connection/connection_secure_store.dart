import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'connection_credentials.dart';

/// Persistence boundary for connection credentials.
///
/// Abstracted so business logic never touches platform channels directly and
/// tests can substitute an in-memory fake. The salt is deliberately NOT part
/// of this contract — it is per-request and must never be persisted.
abstract interface class ConnectionStore {
  /// Reads stored credentials, or `null` if none are saved.
  Future<ConnectionCredentials?> read();

  /// Persists [credentials] to secure storage.
  Future<void> write(ConnectionCredentials credentials);

  /// Removes all stored credentials.
  Future<void> clear();
}

/// [ConnectionStore] backed by the OS secure store (Keychain on macOS).
///
/// Credentials are the only secrets Lossara stores, and they live nowhere else
/// — not in Drift, SharedPreferences, logs, or committed files.
class SecureConnectionStore implements ConnectionStore {
  SecureConnectionStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  static const String _serverUrlKey = 'lossara.connection.server_url';
  static const String _usernameKey = 'lossara.connection.username';
  static const String _passwordKey = 'lossara.connection.password';

  @override
  Future<ConnectionCredentials?> read() async {
    final serverUrl = await _storage.read(key: _serverUrlKey);
    final username = await _storage.read(key: _usernameKey);
    final password = await _storage.read(key: _passwordKey);
    if (serverUrl == null || username == null || password == null) {
      return null;
    }
    return ConnectionCredentials(
      serverUrl: serverUrl,
      username: username,
      password: password,
    );
  }

  @override
  Future<void> write(ConnectionCredentials credentials) async {
    await _storage.write(key: _serverUrlKey, value: credentials.serverUrl);
    await _storage.write(key: _usernameKey, value: credentials.username);
    await _storage.write(key: _passwordKey, value: credentials.password);
  }

  @override
  Future<void> clear() async {
    await _storage.delete(key: _serverUrlKey);
    await _storage.delete(key: _usernameKey);
    await _storage.delete(key: _passwordKey);
  }
}
