/// A music album as surfaced by the Navidrome library.
///
/// Plain, transport-agnostic domain model. It carries only the fields the app
/// currently consumes; the wire DTO may expose more. Identifiers are always
/// strings — Subsonic/Navidrome IDs are opaque and must never be parsed as
/// integers. Fields the protocol may omit are nullable here.
class Album {
  const Album({
    required this.id,
    required this.name,
    this.artist,
    this.artistId,
    this.coverArt,
    this.songCount,
    this.year,
    this.genre,
    this.durationSeconds,
  });

  /// Opaque album identifier. Always a string.
  final String id;

  /// Album title.
  final String name;

  /// Primary album artist name, if the server provided one.
  final String? artist;

  /// Opaque artist identifier, if present. Always a string when set.
  final String? artistId;

  /// Cover-art reference used to fetch artwork, if present.
  final String? coverArt;

  /// Number of tracks on the album, if the server provided it.
  final int? songCount;

  /// Release year, if known.
  final int? year;

  /// Primary genre label, if the server provided one.
  final String? genre;

  /// Total album length in whole seconds, if the server provided it.
  final int? durationSeconds;
}
