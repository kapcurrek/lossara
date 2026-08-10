import AVFoundation
import FlutterMacOS
import Foundation

/// Native macOS audio playback adapter behind the Dart `AudioPlayerContract`.
///
/// Owns a single `AVPlayer` and translates its observed state into the lifecycle
/// events the Dart side expects (loading, ready, playing, paused, stopped,
/// completed, failed). It only reports state AVFoundation actually observes — it
/// never invents optimistic transitions and exposes no output-quality claim
/// (see ADR-004 and audio.md).
///
/// Commands arrive on the `lossara/audio` method channel; lifecycle events are
/// streamed on the `lossara/audio/events` event channel. The stream URL is
/// received as an opaque string and never logged.
final class AudioPlayerChannel: NSObject, FlutterStreamHandler {
  private static let methodChannelName = "lossara/audio"
  private static let eventChannelName = "lossara/audio/events"

  private let player = AVPlayer()
  private var currentItem: AVPlayerItem?
  private var eventSink: FlutterEventSink?

  private var statusObservation: NSKeyValueObservation?
  private var timeControlObservation: NSKeyValueObservation?

  static func register(with registrar: FlutterPluginRegistrar) {
    let instance = AudioPlayerChannel()

    let methodChannel = FlutterMethodChannel(
      name: methodChannelName,
      binaryMessenger: registrar.messenger
    )
    methodChannel.setMethodCallHandler { call, result in
      instance.handle(call, result: result)
    }

    let eventChannel = FlutterEventChannel(
      name: eventChannelName,
      binaryMessenger: registrar.messenger
    )
    eventChannel.setStreamHandler(instance)

    // The registrar retains the handlers; keep the instance alive with them.
    objc_setAssociatedObject(
      methodChannel, &Self.instanceKey, instance, .OBJC_ASSOCIATION_RETAIN
    )
  }

  private static var instanceKey: UInt8 = 0

  // MARK: - FlutterStreamHandler

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    eventSink = events
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    eventSink = nil
    return nil
  }

  // MARK: - Method handling

  private func handle(_ call: FlutterMethodCall, result: FlutterResult) {
    switch call.method {
    case "load":
      guard
        let args = call.arguments as? [String: Any],
        let url = args["url"] as? String,
        let parsed = URL(string: url)
      else {
        result(
          FlutterError(
            code: "bad_args", message: "load requires a url", details: nil
          )
        )
        return
      }
      load(parsed)
      result(nil)
    case "play":
      player.play()
      result(nil)
    case "pause":
      player.pause()
      emit(phase: "paused")
      result(nil)
    case "stop":
      stop()
      result(nil)
    case "dispose":
      dispose()
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  // MARK: - Playback

  private func load(_ url: URL) {
    tearDownItemObservers()
    NotificationCenter.default.removeObserver(self)

    emit(phase: "loading")

    let item = AVPlayerItem(url: url)
    currentItem = item

    statusObservation = item.observe(\.status, options: [.new]) {
      [weak self] item, _ in
      guard let self else { return }
      switch item.status {
      case .readyToPlay:
        self.emit(phase: "ready")
      case .failed:
        self.emit(phase: "failed", reason: self.failureReason(for: item.error))
      default:
        break
      }
    }

    timeControlObservation = player.observe(\.timeControlStatus, options: [.new]) {
      [weak self] player, _ in
      guard let self else { return }
      if player.timeControlStatus == .playing {
        self.emit(phase: "playing")
      }
    }

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(didPlayToEnd),
      name: .AVPlayerItemDidPlayToEndTime,
      object: item
    )
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(didFailToPlayToEnd),
      name: .AVPlayerItemFailedToPlayToEndTime,
      object: item
    )

    player.replaceCurrentItem(with: item)
  }

  private func stop() {
    player.pause()
    player.replaceCurrentItem(with: nil)
    tearDownItemObservers()
    NotificationCenter.default.removeObserver(self)
    currentItem = nil
    emit(phase: "stopped")
  }

  private func dispose() {
    player.pause()
    player.replaceCurrentItem(with: nil)
    tearDownItemObservers()
    NotificationCenter.default.removeObserver(self)
    currentItem = nil
    eventSink = nil
  }

  @objc private func didPlayToEnd(_ notification: Notification) {
    emit(phase: "completed")
  }

  @objc private func didFailToPlayToEnd(_ notification: Notification) {
    let error =
      notification.userInfo?[AVPlayerItemFailedToPlayToEndTimeErrorKey]
      as? NSError
    emit(phase: "failed", reason: failureReason(for: error))
  }

  // MARK: - Helpers

  /// Maps a platform error to a project-owned reason. Decode/format failures map
  /// to `unsupportedFormat`; everything else is treated as a source/network
  /// failure or unknown. The raw error is never forwarded to Dart.
  private func failureReason(for error: Error?) -> String {
    guard let nsError = error as NSError? else { return "unknown" }
    switch nsError.code {
    case AVError.Code.decoderNotFound.rawValue,
      AVError.Code.failedToParse.rawValue,
      AVError.Code.fileFormatNotRecognized.rawValue:
      return "unsupportedFormat"
    default:
      return "source"
    }
  }

  private func emit(phase: String, reason: String? = nil) {
    guard let eventSink else { return }
    var payload: [String: Any] = ["phase": phase]
    if let reason { payload["reason"] = reason }
    eventSink(payload)
  }

  private func tearDownItemObservers() {
    statusObservation?.invalidate()
    statusObservation = nil
    timeControlObservation?.invalidate()
    timeControlObservation = nil
  }
}
