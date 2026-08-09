import 'package:json_annotation/json_annotation.dart';

part 'album_dto.g.dart';

/// The `album` payload of a `getAlbum` response: album header fields plus the
/// ordered `song` list.
///
/// `id` and `name` are always present; every other field is nullable because
/// the protocol permits the server to omit it. IDs are decoded as strings and
/// must never be parsed as integers.
///
/// Generated code lives in `album_dto.g.dart` and must be regenerated with
/// `dart run build_runner build --delete-conflicting-outputs` — never
/// hand-edited.
@JsonSerializable(createToJson: false)
class AlbumDetailDto {
  const AlbumDetailDto({
    required this.id,
    required this.name,
    this.artist,
    this.artistId,
    this.coverArt,
    this.songCount,
    this.duration,
    this.year,
    this.genre,
    required this.song,
  });

  factory AlbumDetailDto.fromJson(Map<String, dynamic> json) =>
      _$AlbumDetailDtoFromJson(json);

  final String id;
  final String name;
  final String? artist;
  final String? artistId;
  final String? coverArt;
  final int? songCount;
  final int? duration;
  final int? year;
  final String? genre;

  /// The album's tracks in server order. A missing `song` key decodes to an
  /// empty list.
  @JsonKey(defaultValue: [])
  final List<SongDto> song;
}

/// A single track entry within a `getAlbum` response.
///
/// `id` and `title` are always present; every other field is nullable. Quality
/// fields (`suffix`, `bitRate`, `samplingRate`, `bitDepth`) describe the source
/// file and may be absent depending on server capabilities.
@JsonSerializable(createToJson: false)
class SongDto {
  const SongDto({
    required this.id,
    required this.title,
    this.artist,
    this.coverArt,
    this.track,
    this.discNumber,
    this.duration,
    this.suffix,
    this.bitRate,
    this.samplingRate,
    this.bitDepth,
    this.channelCount,
  });

  factory SongDto.fromJson(Map<String, dynamic> json) =>
      _$SongDtoFromJson(json);

  final String id;
  final String title;

  /// Track artist, if reported. Present on `search3` song entries, where a
  /// track is shown outside its album context; album-detail tracks share the
  /// album artist and may omit it.
  final String? artist;

  /// Cover-art reference for the track, if reported. On `search3` entries this
  /// is the track's album art, used for the result thumbnail.
  final String? coverArt;

  final int? track;
  final int? discNumber;
  final int? duration;
  final String? suffix;
  final int? bitRate;
  final int? samplingRate;
  final int? bitDepth;
  final int? channelCount;
}
