import 'package:json_annotation/json_annotation.dart';

part 'artist_dto.g.dart';

/// A single artist entry within a `search3` (or `getArtists`) response.
///
/// `id` and `name` are always present; every other field is nullable because
/// the protocol permits the server to omit it. IDs are decoded as strings and
/// must never be parsed as integers.
///
/// Generated code lives in `artist_dto.g.dart` and must be regenerated with
/// `dart run build_runner build --delete-conflicting-outputs` — never
/// hand-edited.
@JsonSerializable(createToJson: false)
class ArtistDto {
  const ArtistDto({
    required this.id,
    required this.name,
    this.coverArt,
    this.albumCount,
  });

  factory ArtistDto.fromJson(Map<String, dynamic> json) =>
      _$ArtistDtoFromJson(json);

  final String id;
  final String name;
  final String? coverArt;
  final int? albumCount;
}
