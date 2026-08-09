// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'album_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AlbumDetailDto _$AlbumDetailDtoFromJson(Map<String, dynamic> json) =>
    AlbumDetailDto(
      id: json['id'] as String,
      name: json['name'] as String,
      artist: json['artist'] as String?,
      artistId: json['artistId'] as String?,
      coverArt: json['coverArt'] as String?,
      songCount: (json['songCount'] as num?)?.toInt(),
      duration: (json['duration'] as num?)?.toInt(),
      year: (json['year'] as num?)?.toInt(),
      genre: json['genre'] as String?,
      song:
          (json['song'] as List<dynamic>?)
              ?.map((e) => SongDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );

SongDto _$SongDtoFromJson(Map<String, dynamic> json) => SongDto(
  id: json['id'] as String,
  title: json['title'] as String,
  artist: json['artist'] as String?,
  coverArt: json['coverArt'] as String?,
  track: (json['track'] as num?)?.toInt(),
  discNumber: (json['discNumber'] as num?)?.toInt(),
  duration: (json['duration'] as num?)?.toInt(),
  suffix: json['suffix'] as String?,
  bitRate: (json['bitRate'] as num?)?.toInt(),
  samplingRate: (json['samplingRate'] as num?)?.toInt(),
  bitDepth: (json['bitDepth'] as num?)?.toInt(),
  channelCount: (json['channelCount'] as num?)?.toInt(),
);
