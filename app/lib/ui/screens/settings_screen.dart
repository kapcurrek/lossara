import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/connection/connection_status.dart';
import '../../features/connection/connection_controller.dart';
import '../../theme/theme.dart';

/// Settings route — shows the current Navidrome connection and lets the user
/// connect or disconnect. Full preferences arrive in a later phase.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(connectionControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Settings', style: AppTypography.h1),
              const SizedBox(height: AppSpacing.lg),
              Text('Connection', style: AppTypography.label),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: switch (status) {
                  AsyncData(:final value) => _ConnectionCard(status: value),
                  AsyncError() => const _ConnectionCard(status: Disconnected()),
                  _ => const Center(child: CircularProgressIndicator()),
                },
              ),
              // TEMPORARY (§ 4.1): debug-only entry point to the playback
              // proof-of-concept. Debug builds only. Remove when § 4.2 ships a
              // real player surface.
              if (kDebugMode)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => context.go('/dev/playback-poc'),
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.textMuted,
                    ),
                    child: const Text('Playback proof-of-concept (dev)'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConnectionCard extends ConsumerWidget {
  const _ConnectionCard({required this.status});

  final ConnectionStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connected = status is Connected ? status as Connected : null;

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
          Row(
            children: [
              Icon(
                connected != null ? Icons.check_circle : Icons.cloud_off,
                size: 20,
                color: connected != null
                    ? AppColors.stateSuccess
                    : AppColors.textMuted,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                connected != null ? 'Connected' : 'Not connected',
                style: AppTypography.body,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          if (connected != null) ...[
            _DetailRow(label: 'Server', value: connected.serverUrl),
            const SizedBox(height: AppSpacing.sm),
            _DetailRow(label: 'Username', value: connected.username),
            const SizedBox(height: AppSpacing.lg),
            OutlinedButton(
              onPressed: () =>
                  ref.read(connectionControllerProvider.notifier).disconnect(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.stateError,
                side: const BorderSide(color: AppColors.stateError),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.borderMd,
                ),
              ),
              child: const Text('Disconnect'),
            ),
          ] else ...[
            Text(
              'Connect a Navidrome server to browse your library.',
              style: AppTypography.bodySub,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: () => context.go('/connect'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accentPrimary,
                foregroundColor: AppColors.textPrimary,
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.borderMd,
                ),
              ),
              child: const Text('Connect'),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 88, child: Text(label, style: AppTypography.caption)),
        Expanded(child: Text(value, style: AppTypography.bodySub)),
      ],
    );
  }
}
