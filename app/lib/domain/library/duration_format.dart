/// The single reusable formatter for track and album durations.
///
/// Pure Dart, no Flutter dependency, so it is unit-testable in isolation and
/// shared by every UI surface that renders a duration. All input is a whole
/// number of seconds as reported by Navidrome; `null` or negative input yields
/// a stable placeholder rather than throwing.
abstract final class DurationFormat {
  /// Placeholder shown when a duration is unknown.
  static const String _placeholder = '--:--';

  /// Formats a track length as `m:ss` (e.g. `4:07`), or `h:mm:ss` for lengths
  /// of an hour or more (e.g. `1:02:05`). Returns [_placeholder] when [seconds]
  /// is `null` or negative.
  static String track(int? seconds) {
    if (seconds == null || seconds < 0) return _placeholder;

    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;

    final twoDigitSecs = secs.toString().padLeft(2, '0');
    if (hours > 0) {
      final twoDigitMinutes = minutes.toString().padLeft(2, '0');
      return '$hours:$twoDigitMinutes:$twoDigitSecs';
    }
    return '$minutes:$twoDigitSecs';
  }

  /// Formats an album's total length for header metadata as a compact
  /// human phrase (e.g. `48 min`, `1 hr 2 min`, `59 sec`). Returns `null` when
  /// [seconds] is `null` or negative so the caller can omit the segment.
  static String? albumTotal(int? seconds) {
    if (seconds == null || seconds < 0) return null;

    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;

    if (hours > 0) {
      return minutes > 0 ? '$hours hr $minutes min' : '$hours hr';
    }
    if (minutes > 0) return '$minutes min';
    return '$seconds sec';
  }
}
