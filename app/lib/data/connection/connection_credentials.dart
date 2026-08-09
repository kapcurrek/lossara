/// The three secrets needed to authenticate against a Navidrome server.
///
/// This type is the only place the password lives in memory outside the
/// secure store and the auth-token computation. [toString] deliberately masks
/// the password so it can never leak into logs or error strings.
class ConnectionCredentials {
  const ConnectionCredentials({
    required this.serverUrl,
    required this.username,
    required this.password,
  });

  /// Normalized server base URL (scheme + host [+ port], no trailing slash).
  final String serverUrl;

  /// Account username.
  final String username;

  /// Account password. Never logged, displayed, or stored outside secure
  /// storage; used only to derive a per-request auth token.
  final String password;

  @override
  bool operator ==(Object other) =>
      other is ConnectionCredentials &&
      other.serverUrl == serverUrl &&
      other.username == username &&
      other.password == password;

  @override
  int get hashCode => Object.hash(serverUrl, username, password);

  @override
  String toString() =>
      'ConnectionCredentials(serverUrl: $serverUrl, username: $username, '
      'password: ****)';
}
