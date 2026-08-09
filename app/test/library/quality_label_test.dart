import 'package:app/domain/library/quality_label.dart';
import 'package:app/domain/library/song.dart';
import 'package:flutter_test/flutter_test.dart';

Song _song({String? suffix, int? bitRate, int? samplingRate, int? bitDepth}) =>
    Song(
      id: 's',
      title: 't',
      suffix: suffix,
      bitRate: bitRate,
      samplingRate: samplingRate,
      bitDepth: bitDepth,
    );

void main() {
  group('lossy / unknown bit depth', () {
    test('bit depth 0 shows format and bitrate, not "0/44.1"', () {
      expect(
        QualityLabel.forSong(
          _song(suffix: 'mp3', bitRate: 320, samplingRate: 44100, bitDepth: 0),
        ),
        'MP3 320kbps',
      );
      expect(
        QualityLabel.forSong(
          _song(suffix: 'mp3', bitRate: 192, samplingRate: 44100, bitDepth: 0),
        ),
        'MP3 192kbps',
      );
      expect(
        QualityLabel.forSong(
          _song(suffix: 'mp3', bitRate: 96, samplingRate: 44100, bitDepth: 0),
        ),
        'MP3 96kbps',
      );
    });

    test('null bit depth falls back to format and bitrate', () {
      expect(
        QualityLabel.forSong(_song(suffix: 'aac', bitRate: 256)),
        'AAC 256kbps',
      );
    });

    test('format alone when no bitrate is reported', () {
      expect(QualityLabel.forSong(_song(suffix: 'mp3')), 'MP3');
    });

    test('bitrate alone when no format is reported', () {
      expect(QualityLabel.forSong(_song(bitRate: 320)), '320kbps');
    });
  });

  group('1-bit Direct Stream (DSD family)', () {
    test('names by the DSD multiple of 44.1 kHz, keeping the file format', () {
      expect(
        QualityLabel.forSong(
          _song(suffix: 'dsf', samplingRate: 5644800, bitDepth: 1),
        ),
        'DSF128',
      );
      expect(
        QualityLabel.forSong(
          _song(suffix: 'dsf', samplingRate: 2822400, bitDepth: 1),
        ),
        'DSF64',
      );
      expect(
        QualityLabel.forSong(
          _song(suffix: 'dff', samplingRate: 11289600, bitDepth: 1),
        ),
        'DFF256',
      );
    });

    test('falls back to a DSD prefix when the format is unknown', () {
      expect(
        QualityLabel.forSong(_song(samplingRate: 2822400, bitDepth: 1)),
        'DSD64',
      );
    });
  });

  group('multi-bit PCM (lossless)', () {
    test('shows depth and integer sample rate', () {
      expect(
        QualityLabel.forSong(
          _song(suffix: 'flac', samplingRate: 96000, bitDepth: 24),
        ),
        'FLAC · 24/96',
      );
    });

    test('keeps one decimal for 44.1 kHz', () {
      expect(
        QualityLabel.forSong(
          _song(suffix: 'flac', samplingRate: 44100, bitDepth: 16),
        ),
        'FLAC · 16/44.1',
      );
    });
  });

  test('returns null when nothing usable was reported', () {
    expect(QualityLabel.forSong(_song()), isNull);
  });
}
