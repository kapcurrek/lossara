import '../../data/navidrome/cover_art_uri_builder.dart';
import '../../domain/library/album.dart';
import '../../domain/library/artist.dart';
import '../../domain/library/song.dart';

/// A search result set prepared for rendering: each artist, album, and track is
/// paired with a [CoverArtRef] (or `null` when the server gave no cover
/// reference or no connection is available), so the widget layer never
/// constructs Subsonic URLs itself.
class SearchResultsView {
  const SearchResultsView({
    required this.artists,
    required this.albums,
    required this.songs,
  });

  final List<ArtistResult> artists;
  final List<AlbumResult> albums;
  final List<TrackResult> songs;

  bool get isEmpty => artists.isEmpty && albums.isEmpty && songs.isEmpty;
}

/// A single artist search result: the domain [Artist] paired with an optional
/// cover-art reference for its thumbnail.
class ArtistResult {
  const ArtistResult({required this.artist, this.cover});

  final Artist artist;
  final CoverArtRef? cover;
}

/// A single album search result: the domain [Album] paired with an optional
/// cover-art reference for its thumbnail.
class AlbumResult {
  const AlbumResult({required this.album, this.cover});

  final Album album;
  final CoverArtRef? cover;
}

/// A single track search result: the domain [Song] paired with an optional
/// cover-art reference (the track's album art) for its thumbnail.
class TrackResult {
  const TrackResult({required this.song, this.cover});

  final Song song;
  final CoverArtRef? cover;
}
