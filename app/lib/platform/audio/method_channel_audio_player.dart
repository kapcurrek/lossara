import 'dart:async';

import 'package:flutter/services.dart';

import 'audio_failure.dart';
import 'audio_player.dart';
import 'playback_state.dart';

/// [AudioPlayerContract] backed by a native platform adapter over Flutter
/// channels.
///
/// Commands are sent on a [MethodChannel]; observed lifecycle arrives on an
/// [EventChannel] and is translated into [PlaybackState]. The native side is the
/// source of truth for state — this class never fabricates a transition, it only
/// relays what the platform reports. Stream URLs are passed through opaquely and
/// never logged.
class MethodChannelAudioPlayer implements AudioPlayerContract {
  MethodChannelAudioPlayer({
    MethodChannel? methodChannel,
    EventChannel? eventChannel,
  }) : _method = methodChannel ?? const MethodChannel(_methodChannelName),
       _events = eventChannel ?? const EventChannel(_eventChannelName) {
    _subscription = _events.receiveBroadcastStream().listen(
      _onEvent,
      onError: (_) => _emit(const PlaybackState.failed(AudioFailure.unknown)),
    );
  }

  static const String _methodChannelName = 'lossara/audio';
  static const String _eventChannelName = 'lossara/audio/events';

  final MethodChannel _method;
  final EventChannel _events;

  final StreamController<PlaybackState> _controller =
      StreamController<PlaybackState>.broadcast();
  StreamSubscription<dynamic>? _subscription;
  PlaybackState _current = PlaybackState.idle;

  @override
  Stream<PlaybackState> get states async* {
    yield _current;
    yield* _controller.stream;
  }

  @override
  Future<void> load(String url, {String? id}) {
    return _method.invokeMethod<void>('load', <String, dynamic>{
      'url': url,
      'id': ?id,
    });
  }

  @override
  Future<void> play() => _method.invokeMethod<void>('play');

  @override
  Future<void> pause() => _method.invokeMethod<void>('pause');

  @override
  Future<void> stop() => _method.invokeMethod<void>('stop');

  @override
  Future<void> dispose() async {
    await _subscription?.cancel();
    _subscription = null;
    await _method.invokeMethod<void>('dispose');
    await _controller.close();
  }

  void _onEvent(dynamic event) {
    if (event is! Map) return;
    final phase = event['phase'];
    if (phase is! String) return;
    _emit(_stateFor(phase, event['reason']));
  }

  PlaybackState _stateFor(String phase, dynamic reason) {
    switch (phase) {
      case 'loading':
        return PlaybackState.loading;
      case 'ready':
        return PlaybackState.ready;
      case 'playing':
        return PlaybackState.playing;
      case 'paused':
        return PlaybackState.paused;
      case 'stopped':
        return PlaybackState.stopped;
      case 'completed':
        return PlaybackState.completed;
      case 'failed':
        return PlaybackState.failed(_failureFor(reason));
      default:
        return _current;
    }
  }

  AudioFailure _failureFor(dynamic reason) {
    switch (reason) {
      case 'source':
        return AudioFailure.source;
      case 'unsupportedFormat':
        return AudioFailure.unsupportedFormat;
      default:
        return AudioFailure.unknown;
    }
  }

  void _emit(PlaybackState state) {
    _current = state;
    if (!_controller.isClosed) _controller.add(state);
  }
}
