import '../../domain/library/album.dart';
import '../../domain/library/album_detail.dart';
import '../../domain/library/song.dart';
import 'dto/album_dto.dart';

/// Translates a wire [SongDto] into a transport-agnostic domain [Song].
///
/// Kept out of the DTOs so the domain model stays free of JSON concerns and the
/// mapping is unit-testable in isolation.
extension SongDtoMapper on SongDto {
  Song toDomain() => Song(
    id: id,
    title: title,
    artist: artist,
    coverArt: coverArt,
    trackNumber: track,
    discNumber: discNumber,
    durationSeconds: duration,
    suffix: suffix,
    bitRate: bitRate,
    samplingRate: samplingRate,
    bitDepth: bitDepth,
    channelCount: channelCount,
  );
}

/// Translates a wire [AlbumDetailDto] into a domain [AlbumDetail], preserving
/// track order.
extension AlbumDetailDtoMapper on AlbumDetailDto {
  AlbumDetail toDomain() => AlbumDetail(
    album: Album(
      id: id,
      name: name,
      artist: artist,
      artistId: artistId,
      coverArt: coverArt,
      songCount: songCount,
      year: year,
      genre: genre,
      durationSeconds: duration,
    ),
    songs: song.map((s) => s.toDomain()).toList(growable: false),
  );
}
