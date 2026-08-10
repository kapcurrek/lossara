// Named constructor parameters intentionally initialize private fields; Dart
// forbids private named initializing formals (`this._apiClient`), so an
// initializer list is the only option and `prefer_initializing_formals` is a
// false positive here.
// ignore_for_file: prefer_initializing_formals

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/navidrome/navidrome_api_client.dart';
import '../../data/navidrome/navidrome_providers.dart';
import '../../platform/audio/audio_player.dart';
import '../../platform/audio/audio_providers.dart';
import '../../platform/audio/playback_state.dart';

/// Live playback lifecycle for the § 4.1 proof-of-concept surface.
///
/// Relays the audio adapter's observed [PlaybackState] stream unchanged, so the
/// screen shows only real, adapter-reported state.
final playbackPocStateProvider = StreamProvider.autoDispose<PlaybackState>((
  ref,
) {
  return ref.watch(audioPlayerProvider).states;
});

/// The controller for the § 4.1 proof-of-concept.
///
/// Resolves a single Navidrome `stream` URL through the API client (the data
/// layer owns auth construction) and drives the platform-agnostic audio
/// contract. It contains no player state itself — lifecycle comes from
/// [playbackPocStateProvider]. This is a controlled developer proof of playback,
/// not the product player (§ 4.2).
final playbackPocControllerProvider =
    Provider.autoDispose<PlaybackPocController>(
      (ref) => PlaybackPocController(
        apiClient: ref.watch(navidromeApiClientProvider),
        player: ref.watch(audioPlayerProvider),
      ),
    );

/// Outcome of a [PlaybackPocController.loadTrack] attempt.
enum PocLoadResult {
  /// The stream URL was resolved and handed to the adapter to load.
  loading,

  /// No server is connected, so no stream URL could be built.
  notConnected,
}

/// Drives the audio contract for the proof-of-concept. Holds no lifecycle state.
class PlaybackPocController {
  PlaybackPocController({
    required NavidromeApiClient apiClient,
    required AudioPlayerContract player,
  }) : _apiClient = apiClient,
       _player = player;

  final NavidromeApiClient _apiClient;
  final AudioPlayerContract _player;

  /// Resolves the authenticated `stream` URL for [songId] and asks the adapter
  /// to load it. Returns [PocLoadResult.notConnected] when no credentials are
  /// stored, so the caller can prompt for connection instead of loading.
  Future<PocLoadResult> loadTrack(String songId) async {
    final builder = await _apiClient.streamUriBuilder();
    if (builder == null) return PocLoadResult.notConnected;

    await _player.load(builder.resolve(songId).toString(), id: songId);
    return PocLoadResult.loading;
  }

  /// Starts or resumes playback of the loaded track.
  Future<void> play() => _player.play();

  /// Pauses playback, retaining position.
  Future<void> pause() => _player.pause();

  /// Stops playback and releases the current item.
  Future<void> stop() => _player.stop();
}
