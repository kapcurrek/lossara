import '../../data/navidrome/cover_art_uri_builder.dart';
import '../../domain/library/album.dart';

/// A recently-added album prepared for the Home grid.
///
/// Pairs a domain [Album] with a [CoverArtRef] (or `null` when the server gave
/// no cover reference or no connection is available). The reference resolves an
/// authenticated URL at render-time size, so the widget layer never constructs
/// Subsonic URLs itself.
class HomeAlbum {
  const HomeAlbum({required this.album, this.cover});

  final Album album;

  /// Cover-art reference, or `null` to render the fallback treatment.
  final CoverArtRef? cover;
}
