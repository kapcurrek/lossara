import 'package:json_annotation/json_annotation.dart';

import 'album_dto.dart';
import 'album_list2_dto.dart';
import 'artist_dto.dart';

part 'search_result3_dto.g.dart';

/// The `searchResult3` payload of a `search3` response: matching artists,
/// albums, and songs.
///
/// Reuses [AlbumDto] and [SongDto] — a search album/track entry has the same
/// shape as its list/detail counterpart. Each list is absent when the server
/// found no matches of that kind; a missing key decodes to an empty list.
///
/// Generated code lives in `search_result3_dto.g.dart` and must be regenerated
/// with `dart run build_runner build --delete-conflicting-outputs` — never
/// hand-edited.
@JsonSerializable(createToJson: false)
class SearchResult3Dto {
  const SearchResult3Dto({
    required this.artist,
    required this.album,
    required this.song,
  });

  factory SearchResult3Dto.fromJson(Map<String, dynamic> json) =>
      _$SearchResult3DtoFromJson(json);

  @JsonKey(defaultValue: [])
  final List<ArtistDto> artist;

  @JsonKey(defaultValue: [])
  final List<AlbumDto> album;

  @JsonKey(defaultValue: [])
  final List<SongDto> song;
}
