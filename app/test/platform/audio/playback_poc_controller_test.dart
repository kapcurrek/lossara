import 'package:app/data/navidrome/navidrome_providers.dart';
import 'package:app/features/playback_poc/playback_poc_controller.dart';
import 'package:app/platform/audio/audio_failure.dart';
import 'package:app/platform/audio/audio_providers.dart';
import 'package:app/platform/audio/playback_state.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../navidrome/fake_navidrome_api_client.dart';
import 'fake_audio_player.dart';

void main() {
  late FakeNavidromeApiClient api;
  late FakeAudioPlayer player;
  late ProviderContainer container;

  setUp(() {
    api = FakeNavidromeApiClient();
    player = FakeAudioPlayer();
    container = ProviderContainer(
      overrides: [
        navidromeApiClientProvider.overrideWithValue(api),
        audioPlayerProvider.overrideWithValue(player),
      ],
    );
    // Keep the state provider subscribed for the whole test.
    container.listen(
      playbackPocStateProvider,
      (_, _) {},
      fireImmediately: true,
    );
  });

  tearDown(() => container.dispose());

  PlaybackPocController controller() =>
      container.read(playbackPocControllerProvider);

  group('loadTrack', () {
    test('resolves the stream URL and loads it with the song id', () async {
      final result = await controller().loadTrack('song-1');

      expect(result, PocLoadResult.loading);
      expect(api.streamBuilderCount, 1);
      expect(player.commands, ['load']);
      expect(player.loadedId, 'song-1');
      expect(player.loadedUrl, contains('/rest/stream'));
      expect(player.loadedUrl, contains('id=song-1'));
    });

    test(
      'returns notConnected and does not load when no server is stored',
      () async {
        api.stream = null;

        final result = await controller().loadTrack('song-1');

        expect(result, PocLoadResult.notConnected);
        expect(player.commands, isEmpty);
      },
    );
  });

  group('transport delegation', () {
    test('play, pause, and stop forward to the adapter', () async {
      final c = controller();
      await c.play();
      await c.pause();
      await c.stop();

      expect(player.commands, ['play', 'pause', 'stop']);
    });
  });

  group('observed lifecycle', () {
    test('relays a full happy-path transition to completion', () async {
      final states = <PlaybackState>[];
      container.listen(playbackPocStateProvider, (_, next) {
        final value = next.value;
        if (value != null) states.add(value);
      });

      for (final state in [
        PlaybackState.loading,
        PlaybackState.ready,
        PlaybackState.playing,
        PlaybackState.paused,
        PlaybackState.playing,
        PlaybackState.completed,
      ]) {
        player.emit(state);
      }
      await Future<void>.delayed(Duration.zero);

      expect(states.map((s) => s.phase), [
        PlaybackPhase.loading,
        PlaybackPhase.ready,
        PlaybackPhase.playing,
        PlaybackPhase.paused,
        PlaybackPhase.playing,
        PlaybackPhase.completed,
      ]);
    });

    test('relays a failure state with its project-owned reason', () async {
      PlaybackState? last;
      container.listen(playbackPocStateProvider, (_, next) {
        if (next.value != null) last = next.value;
      });

      player.emit(const PlaybackState.failed(AudioFailure.unsupportedFormat));
      await Future<void>.delayed(Duration.zero);

      expect(last?.phase, PlaybackPhase.failed);
      expect(last?.failure, AudioFailure.unsupportedFormat);
    });
  });
}
