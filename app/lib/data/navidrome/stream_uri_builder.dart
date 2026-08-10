// Named constructor parameters intentionally initialize private fields; using
// an initializer list keeps the auth context private while still validating it
// at the call site, so `prefer_initializing_formals` is suppressed here.
// ignore_for_file: prefer_initializing_formals

/// Builds authenticated Subsonic `stream` URLs for one playback session.
///
/// Holds a single auth context (`u`, `t`, `s`, `v`, `c`) captured when the
/// current credentials were read, mirroring [CoverArtUriBuilder]. This keeps
/// Subsonic auth construction inside the data layer — the audio adapter receives
/// a ready-to-play URL string and never assembles auth parameters or sees the
/// password.
///
/// Per `.private/docs/context/audio.md`, the request omits `maxBitRate` and
/// `format`, so Navidrome serves the original file whenever possible. The URL
/// embeds the derived token, never the password, and is never logged.
class StreamUriBuilder {
  const StreamUriBuilder({
    required String serverUrl,
    required Map<String, String> authQuery,
  }) : _serverUrl = serverUrl,
       _authQuery = authQuery;

  final String _serverUrl;
  final Map<String, String> _authQuery;

  /// Resolves the authenticated `stream` URL for [songId].
  ///
  /// No transcoding parameters are added, so the server returns the original
  /// file when it can. [songId] is an opaque Subsonic id passed as a query
  /// parameter and encoded by the URI, never concatenated into the path.
  Uri resolve(String songId) {
    return Uri.parse(
      '$_serverUrl/rest/stream',
    ).replace(queryParameters: <String, String>{..._authQuery, 'id': songId});
  }
}
