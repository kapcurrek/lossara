import 'package:app/data/navidrome/dto/album_dto.dart';
import 'package:app/data/navidrome/song_mapper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SongDtoMapper', () {
    test('maps all source quality fields when present', () {
      const dto = SongDto(
        id: 's-1',
        title: 'Opening',
        track: 1,
        discNumber: 1,
        duration: 247,
        suffix: 'flac',
        bitRate: 1411,
        samplingRate: 96000,
        bitDepth: 24,
        channelCount: 6,
      );

      final song = dto.toDomain();

      expect(song.id, 's-1');
      expect(song.channelCount, 6);
      expect(song.title, 'Opening');
      expect(song.trackNumber, 1);
      expect(song.discNumber, 1);
      expect(song.durationSeconds, 247);
      expect(song.suffix, 'flac');
      expect(song.bitRate, 1411);
      expect(song.samplingRate, 96000);
      expect(song.bitDepth, 24);
    });

    test('leaves omitted fields null without inventing values', () {
      const dto = SongDto(id: 's-2', title: 'Untagged');

      final song = dto.toDomain();

      expect(song.trackNumber, isNull);
      expect(song.durationSeconds, isNull);
      expect(song.suffix, isNull);
      expect(song.bitDepth, isNull);
    });
  });

  group('AlbumDetailDtoMapper', () {
    test('maps header fields and preserves track order', () {
      const dto = AlbumDetailDto(
        id: 'al-1',
        name: 'Nightfall',
        artist: 'Someone',
        artistId: 'ar-1',
        coverArt: 'co-1',
        songCount: 2,
        duration: 500,
        year: 2021,
        genre: 'Ambient',
        song: [
          SongDto(id: 's-1', title: 'First', track: 1),
          SongDto(id: 's-2', title: 'Second', track: 2),
        ],
      );

      final detail = dto.toDomain();

      expect(detail.album.id, 'al-1');
      expect(detail.album.name, 'Nightfall');
      expect(detail.album.genre, 'Ambient');
      expect(detail.album.durationSeconds, 500);
      expect(detail.album.year, 2021);
      expect(detail.songs.map((s) => s.id), ['s-1', 's-2']);
    });

    test('preserves string ids without integer parsing', () {
      const dto = AlbumDetailDto(id: '0007', name: 'Zero-padded', song: []);

      final detail = dto.toDomain();
      expect(detail.album.id, '0007');
      expect(detail.songs, isEmpty);
    });
  });
}
