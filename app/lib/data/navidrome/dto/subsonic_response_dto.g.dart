// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subsonic_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SubsonicResponseDto _$SubsonicResponseDtoFromJson(Map<String, dynamic> json) =>
    SubsonicResponseDto(
      status: json['status'] as String,
      version: json['version'] as String?,
      error: json['error'] == null
          ? null
          : SubsonicErrorDto.fromJson(json['error'] as Map<String, dynamic>),
    );

SubsonicErrorDto _$SubsonicErrorDtoFromJson(Map<String, dynamic> json) =>
    SubsonicErrorDto(code: (json['code'] as num?)?.toInt());
