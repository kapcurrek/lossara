import '../../data/navidrome/cover_art_uri_builder.dart';
import '../../domain/library/album_detail.dart';

/// An album detail prepared for rendering: the domain [AlbumDetail] paired with
/// a [CoverArtRef] (or `null` when the server gave no cover reference or no
/// connection is available).
///
/// The reference resolves an authenticated URL at the detail rendition size, so
/// the widget layer never constructs Subsonic URLs itself.
class AlbumDetailView {
  const AlbumDetailView({required this.detail, this.cover});

  final AlbumDetail detail;

  /// Cover-art reference, or `null` to render the fallback treatment.
  final CoverArtRef? cover;
}
