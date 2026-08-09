/// Distinct, user-safe outcomes of a failed connection attempt.
///
/// Each case maps to exactly one non-sensitive message shown in the UI. No
/// case ever carries a URL, credential, token or raw server response — the
/// mapping deliberately collapses transport and protocol detail into a small,
/// safe vocabulary (see § 2.1 Definition of Done).
enum ConnectionFailure {
  /// The entered server address is not a usable http/https URL.
  invalidUrl,

  /// The host could not be reached (DNS failure, refused connection, TLS).
  unreachableHost,

  /// The server did not respond within the allotted time.
  timeout,

  /// Subsonic error 40 — wrong username or password.
  invalidCredentials,

  /// Subsonic error 50, or an HTTP 401/403 — account not authorized.
  unauthorized,

  /// Subsonic error 41 — the server does not support token authentication.
  unsupportedAuth,

  /// The response was not valid Subsonic JSON.
  malformedResponse,

  /// Anything not covered above.
  unknown,
}

/// Maps each failure to a single, non-sensitive, human-readable message.
extension ConnectionFailureMessage on ConnectionFailure {
  String get userMessage => switch (this) {
    ConnectionFailure.invalidUrl =>
      'That server address is not valid. Check the URL and try again.',
    ConnectionFailure.unreachableHost =>
      'Could not reach that server. Check the address and your network.',
    ConnectionFailure.timeout =>
      'The server took too long to respond. Try again in a moment.',
    ConnectionFailure.invalidCredentials => 'Incorrect username or password.',
    ConnectionFailure.unauthorized =>
      'This account is not allowed to access the server.',
    ConnectionFailure.unsupportedAuth =>
      'This server does not support the required authentication method.',
    ConnectionFailure.malformedResponse =>
      'The server responded in an unexpected format. Is this a Navidrome server?',
    ConnectionFailure.unknown =>
      'Something went wrong while connecting. Please try again.',
  };
}
