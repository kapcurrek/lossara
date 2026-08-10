import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio_player.dart';
import 'method_channel_audio_player.dart';

/// The single audio player for the app, behind the platform-agnostic contract.
///
/// Backed by the native macOS adapter over Flutter channels. Overridden with a
/// fake in tests. Disposed with the provider scope so the native player releases
/// its resources.
final audioPlayerProvider = Provider<AudioPlayerContract>((ref) {
  final player = MethodChannelAudioPlayer();
  ref.onDispose(player.dispose);
  return player;
});
