import 'album.dart';
import 'song.dart';

/// A fully-loaded album: its core metadata plus its ordered track list.
///
/// Returned by `getAlbum`. Reuses the plain [Album] domain model for the shared
/// header fields and adds the album's [songs] in server order. Transport and
/// Subsonic concerns stay out of this model.
class AlbumDetail {
  const AlbumDetail({required this.album, required this.songs});

  /// The album's header metadata.
  final Album album;

  /// The album's tracks, in the order the server returned them.
  final List<Song> songs;
}
