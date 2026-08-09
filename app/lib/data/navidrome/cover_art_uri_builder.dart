// Named constructor parameters intentionally initialize private fields; using
// an initializer list keeps the auth context private while still validating it
// at the call site, so `prefer_initializing_formals` is suppressed here.
// ignore_for_file: prefer_initializing_formals

/// A resolved cover-art request: the authenticated URL to fetch and a stable
/// cache key to store it under.
///
/// The [url] carries the rotating Subsonic token (never the password) and is
/// never logged. The [cacheKey] is derived only from stable identity — server,
/// cover id, and the fixed variant label — so it survives token/salt rotation,
/// viewport/device changes, and never contains a secret.
class CoverArtImage {
  const CoverArtImage({required this.url, required this.cacheKey});

  /// Authenticated `getCoverArt` URL for the variant's request size.
  final Uri url;

  /// Stable, secret-free cache key: `<server>:cover-art:<coverArtId>:<label>`.
  final String cacheKey;
}

/// A fixed cover-art rendition. Couples the server `getCoverArt` request size
/// with a stable cache label in one place, so a variant's disk key never drifts
/// with layout, breakpoint, or device pixel ratio.
///
/// Only the Home variant exists today. Album-detail and Now Playing renditions
/// will be added as their own constants when those screens need them.
class CoverArtVariant {
  const CoverArtVariant._({
    required this.requestSize,
    required this.cacheLabel,
  });

  /// The single canonical Home rendition: a 512 px request cached as
  /// `home-512` regardless of the cell's rendered width or device density.
  static const CoverArtVariant home = CoverArtVariant._(
    requestSize: 512,
    cacheLabel: 'home-512',
  );

  /// The canonical Album-detail rendition: a 1024 px request cached as
  /// `detail-1024` regardless of the header's rendered width or device density.
  static const CoverArtVariant detail = CoverArtVariant._(
    requestSize: 1024,
    cacheLabel: 'detail-1024',
  );

  /// The canonical search-result thumbnail rendition: a 256 px request cached as
  /// `search-256`. Result rows are small, so a compact request keeps artwork
  /// light while staying crisp on high-density displays.
  static const CoverArtVariant search = CoverArtVariant._(
    requestSize: 256,
    cacheLabel: 'search-256',
  );

  /// Longest-edge size (px) requested from the server via `getCoverArt`.
  final int requestSize;

  /// Stable label used in the cache key; never a live pixel measurement.
  final String cacheLabel;
}

/// Builds authenticated Subsonic `getCoverArt` URLs for a single grid load.
///
/// Holds one auth context (`u`, `t`, `s`, `v`, `c`) captured when the current
/// credentials were read, so every cover URL it produces shares one salt and
/// token. This keeps auth construction inside the data layer — the UI receives
/// ready [CoverArtImage]s and never assembles Subsonic parameters itself.
///
/// The URLs embed the derived token, never the password, and are never logged.
class CoverArtUriBuilder {
  const CoverArtUriBuilder({
    required String serverUrl,
    required Map<String, String> authQuery,
  }) : _serverUrl = serverUrl,
       _authQuery = authQuery;

  final String _serverUrl;
  final Map<String, String> _authQuery;

  /// Resolves the authenticated request for [coverArtId] in the given [variant].
  ///
  /// The returned [CoverArtImage.cacheKey] depends only on the server identity,
  /// [coverArtId], and the variant's fixed label — never on the rotating token,
  /// salt, password, full URL, or any live pixel measurement — so the same
  /// artwork resolves to one cache entry across salt rotations, viewport and
  /// device changes, and app restarts.
  CoverArtImage resolve(String coverArtId, CoverArtVariant variant) {
    final url = Uri.parse('$_serverUrl/rest/getCoverArt').replace(
      queryParameters: <String, String>{
        ..._authQuery,
        'id': coverArtId,
        'size': '${variant.requestSize}',
      },
    );
    return CoverArtImage(
      url: url,
      cacheKey: '$_serverUrl:cover-art:$coverArtId:${variant.cacheLabel}',
    );
  }
}

/// A single album's cover, pairing the batch [CoverArtUriBuilder] with the
/// album's cover id so the UI can resolve a fixed-variant URL without ever
/// constructing Subsonic parameters itself.
class CoverArtRef {
  const CoverArtRef({
    required CoverArtUriBuilder builder,
    required String coverArtId,
  }) : _builder = builder,
       _coverArtId = coverArtId;

  final CoverArtUriBuilder _builder;
  final String _coverArtId;

  /// Resolves this cover in the canonical Home rendition ([CoverArtVariant.home]).
  CoverArtImage resolveHome() =>
      _builder.resolve(_coverArtId, CoverArtVariant.home);

  /// Resolves this cover in the canonical Album-detail rendition
  /// ([CoverArtVariant.detail]).
  CoverArtImage resolveDetail() =>
      _builder.resolve(_coverArtId, CoverArtVariant.detail);

  /// Resolves this cover in the canonical search-thumbnail rendition
  /// ([CoverArtVariant.search]).
  CoverArtImage resolveSearch() =>
      _builder.resolve(_coverArtId, CoverArtVariant.search);
}
