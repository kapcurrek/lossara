/// Whether Lossara currently holds a verified Navidrome connection.
///
/// Plain domain model: no framework, storage or network types. The `password`
/// is intentionally absent here — the domain only cares whether a connection
/// exists and how to label it, never about the secret itself.
sealed class ConnectionStatus {
  const ConnectionStatus();
}

/// No verified connection is stored; the user must run connection setup.
final class Disconnected extends ConnectionStatus {
  const Disconnected();
}

/// A connection was verified and persisted in secure storage.
final class Connected extends ConnectionStatus {
  const Connected({required this.serverUrl, required this.username});

  /// Normalized server base URL (no trailing slash). Safe to display.
  final String serverUrl;

  /// Account username. Safe to display.
  final String username;
}
