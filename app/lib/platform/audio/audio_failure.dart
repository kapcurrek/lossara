/// Project-owned reasons audio playback can fail.
///
/// The native adapter reports platform errors as one of these values; UI and
/// business logic map them to safe messages. Raw platform error strings,
/// codes, or stream URLs never leave the adapter — see
/// `.private/docs/context/audio.md`.
enum AudioFailure {
  /// The adapter could not load or reach the stream (network, bad URL, server
  /// error) before playback could start.
  source,

  /// The container/codec could not be decoded by the platform audio pipeline.
  unsupportedFormat,

  /// Playback failed for a reason the adapter could not classify.
  unknown,
}
