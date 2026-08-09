import '../../domain/library/artist.dart';
import 'dto/artist_dto.dart';

/// Translates a wire [ArtistDto] into a transport-agnostic domain [Artist].
///
/// Kept out of the DTO so the domain model stays free of JSON concerns and the
/// mapping is unit-testable in isolation.
extension ArtistDtoMapper on ArtistDto {
  Artist toDomain() =>
      Artist(id: id, name: name, coverArt: coverArt, albumCount: albumCount);
}
