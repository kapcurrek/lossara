/// A music artist as surfaced by the Navidrome library.
///
/// Plain, transport-agnostic domain model carrying only the fields the app
/// currently consumes. Identifiers are always strings — Subsonic/Navidrome IDs
/// are opaque and must never be parsed as integers. Fields the protocol may
/// omit are nullable here.
class Artist {
  const Artist({
    required this.id,
    required this.name,
    this.coverArt,
    this.albumCount,
  });

  /// Opaque artist identifier. Always a string.
  final String id;

  /// Artist name.
  final String name;

  /// Cover-art reference used to fetch artwork, if present.
  final String? coverArt;

  /// Number of albums by this artist, if the server provided it.
  final int? albumCount;
}
