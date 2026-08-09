import 'package:json_annotation/json_annotation.dart';

part 'album_list2_dto.g.dart';

/// The `albumList2` payload of a `getAlbumList2` response: a list of albums.
///
/// Generated code lives in `album_list2_dto.g.dart` and must be regenerated
/// with `dart run build_runner build --delete-conflicting-outputs` — never
/// hand-edited.
@JsonSerializable(createToJson: false)
class AlbumList2Dto {
  const AlbumList2Dto({required this.album});

  factory AlbumList2Dto.fromJson(Map<String, dynamic> json) =>
      _$AlbumList2DtoFromJson(json);

  /// The albums in the list. Absent or empty when the server has none; a
  /// missing `album` key decodes to an empty list.
  @JsonKey(defaultValue: [])
  final List<AlbumDto> album;
}

/// A single album entry within a `getAlbumList2` response.
///
/// `id` and `name` are always present; every other field is nullable because
/// the protocol permits the server to omit it. IDs are decoded as strings and
/// must never be parsed as integers.
@JsonSerializable(createToJson: false)
class AlbumDto {
  const AlbumDto({
    required this.id,
    required this.name,
    this.artist,
    this.artistId,
    this.coverArt,
    this.songCount,
    this.duration,
    this.year,
    this.genre,
  });

  factory AlbumDto.fromJson(Map<String, dynamic> json) =>
      _$AlbumDtoFromJson(json);

  final String id;
  final String name;
  final String? artist;
  final String? artistId;
  final String? coverArt;
  final int? songCount;
  final int? duration;
  final int? year;
  final String? genre;
}
