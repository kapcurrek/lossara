import 'song.dart';

/// Maps a track's source channel count to a familiar surround label.
///
/// Pure Dart, source-only: it names the layout the server reported for the
/// original file (e.g. 6 channels → `5.1`), never an output or playback claim.
/// Mono and stereo return `null` — they are the default and get no badge — as
/// does any count without an unambiguous common label. See
/// `.private/docs/context/audio.md`.
abstract final class ChannelLabel {
  /// Unambiguous `N.1` surround layouts (each has a dedicated LFE channel).
  static const Map<int, String> _surround = {6: '5.1', 7: '6.1', 8: '7.1'};

  /// Returns the surround label for [song], or `null` when the channel count is
  /// absent, mono/stereo, or not a recognised surround layout.
  static String? forSong(Song song) => _surround[song.channelCount];
}
