import 'song.dart';

/// Builds a compact, source-only quality tag for a track.
///
/// Pure Dart, no Flutter dependency, so it is unit-testable in isolation. It
/// describes only the source file the server reported — the format, and either
/// the DSD rate, the PCM bit depth / sample rate, or the lossy bitrate. It is
/// never an output or playback claim; Lossara does not infer what the OS audio
/// path delivers. See `.private/docs/context/audio.md`.
abstract final class QualityLabel {
  /// The 44.1 kHz base rate that DSD rates are expressed as a multiple of
  /// (DSD64 = 64 × 44.1 kHz, DSD128 = 128 ×, and so on).
  static const int _dsdBaseHz = 44100;

  /// Returns the quality tag for [song], or `null` when the server reported
  /// nothing usable.
  ///
  /// - **1-bit Direct Stream** (DSD/DSF/DFF): named by the DSD multiple of
  ///   44.1 kHz, e.g. a 5.6448 MHz `.dsf` becomes `DSF128`.
  /// - **Multi-bit PCM** with a real depth and rate: e.g. `FLAC · 24/96`.
  /// - **Lossy or unknown-depth** (MP3, AAC, …): the format with its source
  ///   bitrate, e.g. `MP3 320kbps`.
  static String? forSong(Song song) {
    final format = song.suffix?.toUpperCase();
    final bitDepth = song.bitDepth;
    final sampleRate = song.samplingRate;

    // 1-bit Direct Stream: rate matters, depth does not — express it as the
    // familiar DSD multiple rather than "1/5644.8".
    if (bitDepth == 1 && sampleRate != null && sampleRate > 0) {
      final multiple = (sampleRate / _dsdBaseHz).round();
      return '${format ?? 'DSD'}$multiple';
    }

    // Multi-bit PCM with a genuine depth and rate (lossless): show both.
    if (bitDepth != null && bitDepth > 1 && sampleRate != null) {
      final khz = sampleRate / 1000;
      final khzText = khz == khz.roundToDouble()
          ? khz.toStringAsFixed(0)
          : khz.toStringAsFixed(1);
      final hiRes = '$bitDepth/$khzText';
      return format == null ? hiRes : '$format · $hiRes';
    }

    // Lossy or unknown-depth (bit depth null or 0): bit depth is meaningless,
    // so show the bitrate instead.
    final bitRate = song.bitRate;
    if (format != null && bitRate != null) return '$format ${bitRate}kbps';
    if (format != null) return format;
    if (bitRate != null) return '${bitRate}kbps';
    return null;
  }
}
