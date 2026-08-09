import '../../domain/library/album.dart';
import 'dto/album_list2_dto.dart';

/// Translates wire [AlbumDto]s into transport-agnostic domain [Album]s.
///
/// Kept out of the DTOs so the domain model stays free of JSON concerns and the
/// mapping is unit-testable in isolation.
extension AlbumDtoMapper on AlbumDto {
  Album toDomain() => Album(
    id: id,
    name: name,
    artist: artist,
    artistId: artistId,
    coverArt: coverArt,
    songCount: songCount,
    year: year,
    genre: genre,
    durationSeconds: duration,
  );
}

/// Maps a full album list payload to domain models, preserving order.
List<Album> mapAlbumList2(AlbumList2Dto dto) =>
    dto.album.map((a) => a.toDomain()).toList(growable: false);
