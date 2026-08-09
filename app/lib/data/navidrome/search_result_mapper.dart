import '../../domain/library/search_results.dart';
import 'album_mapper.dart';
import 'artist_mapper.dart';
import 'dto/search_result3_dto.dart';
import 'song_mapper.dart';

/// Maps a `search3` payload to domain [SearchResults], preserving server order
/// within each group. Reuses the album and song mappers for the shared entry
/// shapes.
SearchResults mapSearchResult3(SearchResult3Dto dto) => SearchResults(
  artists: dto.artist.map((a) => a.toDomain()).toList(growable: false),
  albums: dto.album.map((a) => a.toDomain()).toList(growable: false),
  songs: dto.song.map((s) => s.toDomain()).toList(growable: false),
);
