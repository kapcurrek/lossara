// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_list2_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlbumList2Dto _$AlbumList2DtoFromJson(Map<String, dynamic> json) =>
    AlbumList2Dto(
      album:
          (json['album'] as List<dynamic>?)
              ?.map((e) => AlbumDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

AlbumDto _$AlbumDtoFromJson(Map<String, dynamic> json) => AlbumDto(
  id: json['id'] as String,
  name: json['name'] as String,
  artist: json['artist'] as String?,
  artistId: json['artistId'] as String?,
  coverArt: json['coverArt'] as String?,
  songCount: (json['songCount'] as num?)?.toInt(),
  duration: (json['duration'] as num?)?.toInt(),
  year: (json['year'] as num?)?.toInt(),
  genre: json['genre'] as String?,
);
