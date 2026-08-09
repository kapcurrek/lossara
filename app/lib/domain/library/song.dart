/// A single track within an album, as surfaced by the Navidrome library.
///
/// Plain, transport-agnostic domain model carrying only the fields the app
/// currently consumes. Identifiers are always strings — Subsonic/Navidrome IDs
/// are opaque and must never be parsed as integers. Fields the protocol may
/// omit are nullable here.
///
/// Quality fields describe the **source** file as reported by the server
/// (format, bitrate, sample rate, bit depth). They are never an output/playback
/// claim — Lossara does not infer what the OS audio path actually delivers. See
/// `.private/docs/context/audio.md`.
class Song {
  const Song({
    required this.id,
    required this.title,
    this.artist,
    this.coverArt,
    this.trackNumber,
    this.discNumber,
    this.durationSeconds,
    this.suffix,
    this.bitRate,
    this.samplingRate,
    this.bitDepth,
    this.channelCount,
  });

  /// Opaque song identifier. Always a string.
  final String id;

  /// Track title.
  final String title;

  /// Track artist name, if the server provided one. Populated for search
  /// results, where a track is shown outside its album context.
  final String? artist;

  /// Cover-art reference used to fetch the track's artwork, if present.
  final String? coverArt;

  /// Position within its disc, if the server provided one.
  final int? trackNumber;

  /// Disc number for multi-disc releases, if present.
  final int? discNumber;

  /// Track length in whole seconds, if known.
  final int? durationSeconds;

  /// Source container/format suffix (e.g. `flac`, `mp3`), if reported.
  final String? suffix;

  /// Source bitrate in kbps, if reported.
  final int? bitRate;

  /// Source sample rate in Hz (OpenSubsonic), if reported.
  final int? samplingRate;

  /// Source bit depth in bits (OpenSubsonic), if reported.
  final int? bitDepth;

  /// Number of source audio channels (OpenSubsonic), if reported. Used to label
  /// surround content (e.g. 6 → 5.1, 8 → 7.1).
  final int? channelCount;
}
