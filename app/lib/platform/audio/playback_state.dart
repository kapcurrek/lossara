import 'audio_failure.dart';

/// The explicit playback lifecycle an [AudioPlayerContract] reports.
///
/// These are *observed* states relayed from the platform audio pipeline, not
/// optimistic guesses. `failed` always carries an [AudioFailure]; every other
/// value carries none.
enum PlaybackPhase {
  /// No media has been loaded yet, or playback was stopped and released.
  idle,

  /// A track is being prepared (buffering/opening) but is not yet playable.
  loading,

  /// The track is prepared and can play, but is not currently playing.
  ready,

  /// The track is actively playing.
  playing,

  /// Playback is paused and can be resumed from the current position.
  paused,

  /// Playback was explicitly stopped by a command.
  stopped,

  /// The track played to its natural end.
  completed,

  /// Playback failed; see [PlaybackState.failure].
  failed,
}

/// Immutable snapshot of the player's observed lifecycle.
///
/// Carries the current [phase] and, only when [phase] is [PlaybackPhase.failed],
/// the project-owned [failure]. No position, duration, or output-quality data is
/// exposed at this stage — § 4.1 proves lifecycle only.
class PlaybackState {
  const PlaybackState._(this.phase, this.failure);

  /// The current observed lifecycle phase.
  final PlaybackPhase phase;

  /// The failure reason when [phase] is [PlaybackPhase.failed]; otherwise null.
  final AudioFailure? failure;

  static const PlaybackState idle = PlaybackState._(PlaybackPhase.idle, null);
  static const PlaybackState loading = PlaybackState._(
    PlaybackPhase.loading,
    null,
  );
  static const PlaybackState ready = PlaybackState._(PlaybackPhase.ready, null);
  static const PlaybackState playing = PlaybackState._(
    PlaybackPhase.playing,
    null,
  );
  static const PlaybackState paused = PlaybackState._(
    PlaybackPhase.paused,
    null,
  );
  static const PlaybackState stopped = PlaybackState._(
    PlaybackPhase.stopped,
    null,
  );
  static const PlaybackState completed = PlaybackState._(
    PlaybackPhase.completed,
    null,
  );

  /// A failed state carrying its project-owned [AudioFailure] reason.
  const PlaybackState.failed(AudioFailure failure)
    : this._(PlaybackPhase.failed, failure);

  @override
  bool operator ==(Object other) =>
      other is PlaybackState &&
      other.phase == phase &&
      other.failure == failure;

  @override
  int get hashCode => Object.hash(phase, failure);

  @override
  String toString() => failure == null
      ? 'PlaybackState(${phase.name})'
      : 'PlaybackState(${phase.name}, $failure)';
}
