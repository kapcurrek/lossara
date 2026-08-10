import 'playback_state.dart';

/// The narrow, platform-agnostic audio playback contract.
///
/// UI and business logic depend only on this interface; they never import a
/// platform audio class. A native adapter implements it per OS (macOS first, via
/// AVFoundation — see `ADR-004`), and a fake implementation drives tests.
///
/// The adapter is given a ready-to-play stream URL as an opaque string; it never
/// constructs Subsonic auth parameters and never sees credentials. It reports
/// only *observed* lifecycle via [states] — it does not invent state
/// optimistically, and exposes no output-quality claim.
abstract interface class AudioPlayerContract {
  /// The observed playback lifecycle. Emits the latest [PlaybackState] and every
  /// subsequent transition. Implementations should surface the current state to
  /// new listeners.
  Stream<PlaybackState> get states;

  /// Loads [url] and prepares it for playback, transitioning through
  /// [PlaybackPhase.loading] to [PlaybackPhase.ready]. [id] is an optional
  /// opaque track identifier for correlation only; it is never logged.
  ///
  /// [url] is a fully-formed, authenticated stream URL built by the data layer.
  Future<void> load(String url, {String? id});

  /// Starts or resumes playback of the currently loaded track.
  Future<void> play();

  /// Pauses playback, retaining position for a later [play].
  Future<void> pause();

  /// Stops playback and releases the current item, returning to
  /// [PlaybackPhase.stopped].
  Future<void> stop();

  /// Releases all player resources. The instance must not be used afterwards.
  Future<void> dispose();
}
