import 'package:json_annotation/json_annotation.dart';

part 'subsonic_response_dto.g.dart';

/// The `subsonic-response` envelope common to every Subsonic/OpenSubsonic
/// reply. Only the fields the client inspects to determine success or failure
/// are modelled here; endpoint-specific payloads are decoded separately.
///
/// Generated code lives in `subsonic_response_dto.g.dart` and must be
/// regenerated with `dart run build_runner build --delete-conflicting-outputs`
/// — never hand-edited.
@JsonSerializable(createToJson: false)
class SubsonicResponseDto {
  const SubsonicResponseDto({required this.status, this.version, this.error});

  factory SubsonicResponseDto.fromJson(Map<String, dynamic> json) =>
      _$SubsonicResponseDtoFromJson(json);

  /// `ok` on success, `failed` otherwise.
  final String status;

  /// Reported API version, if present.
  final String? version;

  /// Present only when [status] is not `ok`.
  final SubsonicErrorDto? error;
}

/// The `error` object carried by a failed Subsonic response. Only the code is
/// used for mapping; the message is intentionally not surfaced to users.
@JsonSerializable(createToJson: false)
class SubsonicErrorDto {
  const SubsonicErrorDto({this.code});

  factory SubsonicErrorDto.fromJson(Map<String, dynamic> json) =>
      _$SubsonicErrorDtoFromJson(json);

  /// Subsonic error code (e.g. 40, 41, 50, 70).
  final int? code;
}
