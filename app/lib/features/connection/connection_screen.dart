import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/connection/connection_credentials.dart';
import '../../data/connection/connection_url.dart';
import '../../domain/connection/connection_failure.dart';
import '../../theme/theme.dart';
import 'connection_form_controller.dart';

/// First-run connection setup screen (§ 2.1).
///
/// Collects server URL, username and password, runs a single explicit "Test
/// connection" action, and routes Home on success. Validation and the ping are
/// delegated to the data and controller layers — this widget only handles
/// input, the insecure-HTTP confirmation dialog, and navigation.
class ConnectionScreen extends ConsumerStatefulWidget {
  const ConnectionScreen({super.key});

  @override
  ConsumerState<ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends ConsumerState<ConnectionScreen> {
  final _urlController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    // Clear any failure left over from a previous visit to this screen.
    Future.microtask(
      () => ref.read(connectFormControllerProvider.notifier).clearFailure(),
    );
  }

  @override
  void dispose() {
    _urlController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    FocusScope.of(context).unfocus();
    final controller = ref.read(connectFormControllerProvider.notifier);

    final uri = ConnectionUrl.normalize(_urlController.text);
    if (uri == null) {
      controller.showInvalidUrl();
      return;
    }

    if (ConnectionUrl.requiresInsecureHttpConfirmation(uri)) {
      final confirmed = await _confirmInsecureHttp();
      if (!confirmed) return;
    }

    final credentials = ConnectionCredentials(
      serverUrl: uri.toString(),
      username: _usernameController.text.trim(),
      password: _passwordController.text,
    );

    final success = await controller.submit(credentials);
    if (success && mounted) {
      context.go('/');
    }
  }

  /// Blocking confirmation for unencrypted remote HTTP. Defaults to Cancel and
  /// is never persisted — the user must confirm on every attempt.
  Future<bool> _confirmInsecureHttp() async {
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.bgElevated,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.borderLg),
        title: const Text('Connect without encryption?'),
        content: const Text(
          'This server uses plain http://. Your username and password would be '
          'sent without transport encryption. Only continue on a network you '
          'trust.',
          style: AppTypography.bodySub,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.stateError),
            child: const Text('Connect anyway'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final formState = ref.watch(connectFormControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: AppColors.bgPrimary,
        title: const Text('Connect to Navidrome'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Server', style: AppTypography.h1),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Enter your Navidrome server address and account. Nothing is '
                  'saved until the connection is verified.',
                  style: AppTypography.bodySub,
                ),
                const SizedBox(height: AppSpacing.xl),
                TextField(
                  key: const Key('connection-url-field'),
                  controller: _urlController,
                  enabled: !formState.submitting,
                  keyboardType: TextInputType.url,
                  autocorrect: false,
                  onChanged: (_) => _onFieldChanged(),
                  decoration: _decoration(
                    'Server URL',
                    hint: 'https://music.example.com',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  key: const Key('connection-username-field'),
                  controller: _usernameController,
                  enabled: !formState.submitting,
                  autocorrect: false,
                  onChanged: (_) => _onFieldChanged(),
                  decoration: _decoration('Username'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  key: const Key('connection-password-field'),
                  controller: _passwordController,
                  enabled: !formState.submitting,
                  obscureText: _obscurePassword,
                  onChanged: (_) => _onFieldChanged(),
                  onSubmitted: (_) => _onSubmit(),
                  decoration: _decoration(
                    'Password',
                    suffix: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: AppColors.textMuted,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                ),
                if (formState.failure != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  _ErrorMessage(failure: formState.failure!),
                ],
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: formState.submitting ? null : _onSubmit,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accentPrimary,
                    foregroundColor: AppColors.textPrimary,
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.borderMd,
                    ),
                  ),
                  child: formState.submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.textPrimary,
                          ),
                        )
                      : const Text('Test connection'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Clears the visible error as soon as the user edits any field.
  void _onFieldChanged() {
    ref.read(connectFormControllerProvider.notifier).clearFailure();
  }

  InputDecoration _decoration(String label, {String? hint, Widget? suffix}) {
    const border = OutlineInputBorder(
      borderRadius: AppRadius.borderMd,
      borderSide: BorderSide(color: AppColors.borderDefault),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      filled: true,
      fillColor: AppColors.bgElevated,
      suffixIcon: suffix,
      border: border,
      enabledBorder: border,
      focusedBorder: const OutlineInputBorder(
        borderRadius: AppRadius.borderMd,
        borderSide: BorderSide(color: AppColors.accentPrimary, width: 2),
      ),
    );
  }
}

/// User-safe error line shown beneath the form fields.
class _ErrorMessage extends StatelessWidget {
  const _ErrorMessage({required this.failure});

  final ConnectionFailure failure;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.error_outline, size: 18, color: AppColors.stateError),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            failure.userMessage,
            style: AppTypography.bodySub.copyWith(color: AppColors.stateError),
          ),
        ),
      ],
    );
  }
}
