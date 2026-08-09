import 'album.dart';
import 'artist.dart';
import 'song.dart';

/// The combined result of a library search: matching artists, albums, and
/// tracks, each in the order the server returned them.
///
/// Returned by `search3`. Reuses the plain [Artist], [Album], and [Song] domain
/// models; transport and Subsonic concerns stay out of this model.
class SearchResults {
  const SearchResults({
    required this.artists,
    required this.albums,
    required this.songs,
  });

  /// An empty result set, used for the empty-query state.
  static const SearchResults empty = SearchResults(
    artists: [],
    albums: [],
    songs: [],
  );

  final List<Artist> artists;
  final List<Album> albums;
  final List<Song> songs;

  /// `true` when the server returned no artists, albums, or tracks.
  bool get isEmpty => artists.isEmpty && albums.isEmpty && songs.isEmpty;
}
