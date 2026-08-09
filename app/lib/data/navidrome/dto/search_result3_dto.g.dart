// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'search_result3_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SearchResult3Dto _$SearchResult3DtoFromJson(Map<String, dynamic> json) =>
    SearchResult3Dto(
      artist:
          (json['artist'] as List<dynamic>?)
              ?.map((e) => ArtistDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      album:
          (json['album'] as List<dynamic>?)
              ?.map((e) => AlbumDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      song:
          (json['song'] as List<dynamic>?)
              ?.map((e) => SongDto.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
