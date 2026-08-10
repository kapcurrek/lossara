import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/playback_poc/playback_poc_controller.dart';
import '../../platform/audio/audio_failure.dart';
import '../../platform/audio/playback_state.dart';
import '../../theme/theme.dart';

/// Developer-only proof-of-concept for § 4.1 macOS audio playback.
///
/// Not part of the product navigation and not the § 4.2 player. It streams one
/// real Navidrome track by id and shows the adapter's observed lifecycle, so the
/// native playback path can be smoke-tested end-to-end. It makes no
/// output-quality claim — it reports lifecycle only.
class PlaybackPocScreen extends ConsumerStatefulWidget {
  const PlaybackPocScreen({super.key});

  @override
  ConsumerState<PlaybackPocScreen> createState() => _PlaybackPocScreenState();
}

class _PlaybackPocScreenState extends ConsumerState<PlaybackPocScreen> {
  final TextEditingController _songId = TextEditingController();
  String? _notice;

  @override
  void dispose() {
    _songId.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final id = _songId.text.trim();
    if (id.isEmpty) {
      setState(() => _notice = 'Enter a Navidrome song id to load.');
      return;
    }
    final result = await ref.read(playbackPocControllerProvider).loadTrack(id);
    setState(() {
      _notice = switch (result) {
        PocLoadResult.loading => null,
        PocLoadResult.notConnected =>
          'Not connected — connect a server in Settings first.',
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(playbackPocControllerProvider);
    final state = ref.watch(playbackPocStateProvider);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgPrimary,
        title: Text('Playback proof-of-concept', style: AppTypography.h2),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Developer harness (§ 4.1). Streams one real track and shows '
                'observed playback state. No quality claim is made.',
                style: AppTypography.bodySub,
              ),
              const SizedBox(height: AppSpacing.lg),
              TextField(
                controller: _songId,
                style: AppTypography.body,
                decoration: InputDecoration(
                  labelText: 'Navidrome song id',
                  labelStyle: AppTypography.caption,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.borderMd,
                    borderSide: const BorderSide(
                      color: AppColors.borderDefault,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.borderMd,
                    borderSide: const BorderSide(
                      color: AppColors.accentPrimary,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  FilledButton(
                    onPressed: _load,
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.accentPrimary,
                      foregroundColor: AppColors.textPrimary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.borderMd,
                      ),
                    ),
                    child: const Text('Load'),
                  ),
                  _PocButton(label: 'Play', onPressed: controller.play),
                  _PocButton(label: 'Pause', onPressed: controller.pause),
                  _PocButton(label: 'Stop', onPressed: controller.stop),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              _StateCard(state: state, notice: _notice),
            ],
          ),
        ),
      ),
    );
  }
}

class _PocButton extends StatelessWidget {
  const _PocButton({required this.label, required this.onPressed});

  final String label;
  final Future<void> Function() onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () => onPressed(),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: AppColors.borderDefault),
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.borderMd),
      ),
      child: Text(label),
    );
  }
}

class _StateCard extends StatelessWidget {
  const _StateCard({required this.state, required this.notice});

  final AsyncValue<PlaybackState> state;
  final String? notice;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: AppColors.borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Observed state', style: AppTypography.label),
          const SizedBox(height: AppSpacing.sm),
          Text(_phaseLabel(state), style: AppTypography.body),
          if (notice != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              notice!,
              style: AppTypography.bodySub.copyWith(
                color: AppColors.stateError,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _phaseLabel(AsyncValue<PlaybackState> state) {
    final value = state.value;
    if (value == null) return 'idle';
    final phase = value.phase.name;
    final failure = value.failure;
    if (failure == null) return phase;
    return '$phase — ${_failureLabel(failure)}';
  }

  String _failureLabel(AudioFailure failure) => switch (failure) {
    AudioFailure.source => 'could not load the track',
    AudioFailure.unsupportedFormat => 'format not supported',
    AudioFailure.unknown => 'playback failed',
  };
}
