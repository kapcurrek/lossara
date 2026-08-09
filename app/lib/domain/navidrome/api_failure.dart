/// Reusable, non-sensitive classification of a failed Navidrome API call.
///
/// This is the API-layer vocabulary shared by every Navidrome request. It is
/// deliberately separate from the connection-setup UI's `ConnectionFailure`:
/// the connection flow maps these cases into its own smaller set, while data
/// features (album lists, etc.) consume `ApiFailure` directly. No case ever
/// carries a URL, credential, token, or raw response body.
enum ApiFailure {
  /// The host could not be reached (DNS failure, refused connection, TLS).
  network,

  /// The server did not respond within the allotted time.
  timeout,

  /// Subsonic error 50, or an HTTP 401/403 — account not authorized, or no
  /// credentials are available to authenticate the request.
  unauthorized,

  /// Subsonic error 40 — wrong username or password.
  invalidCredentials,

  /// Subsonic error 41 — the server does not support token authentication.
  unsupportedAuth,

  /// Subsonic error 70, or an HTTP 404 — the requested data was not found.
  notFound,

  /// The response was not valid Subsonic JSON.
  malformedResponse,

  /// Anything not covered above.
  unknown,
}

/// Thrown by data-returning Navidrome API calls when they cannot produce a
/// result. Carries only an [ApiFailure] — never a message with sensitive
/// request or response detail.
///
/// Non-data calls (e.g. ping) return an [ApiFailure] value instead of throwing,
/// because the caller treats failure as an expected outcome rather than an
/// exception.
class ApiException implements Exception {
  const ApiException(this.failure);

  final ApiFailure failure;

  @override
  String toString() => 'ApiException(${failure.name})';
}
