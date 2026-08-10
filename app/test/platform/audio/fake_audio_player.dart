import 'dart:async';

import 'package:app/platform/audio/audio_player.dart';
import 'package:app/platform/audio/playback_state.dart';

/// In-memory [AudioPlayerContract] for tests.
///
/// Records commands and lets a test drive the observed lifecycle by pushing
/// [PlaybackState]s onto [states] via [emit]. No real audio or channels.
class FakeAudioPlayer implements AudioPlayerContract {
  final StreamController<PlaybackState> _controller =
      StreamController<PlaybackState>.broadcast();

  final List<String> commands = <String>[];
  String? loadedUrl;
  String? loadedId;
  bool disposed = false;

  /// Pushes an observed [state] to listeners of [states].
  void emit(PlaybackState state) => _controller.add(state);

  @override
  Stream<PlaybackState> get states => _controller.stream;

  @override
  Future<void> load(String url, {String? id}) async {
    commands.add('load');
    loadedUrl = url;
    loadedId = id;
  }

  @override
  Future<void> play() async => commands.add('play');

  @override
  Future<void> pause() async => commands.add('pause');

  @override
  Future<void> stop() async => commands.add('stop');

  @override
  Future<void> dispose() async {
    disposed = true;
    await _controller.close();
  }
}
