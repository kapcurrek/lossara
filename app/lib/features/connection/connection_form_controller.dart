import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/connection/connection_credentials.dart';
import '../../data/connection/connection_repository.dart';
import '../../domain/connection/connection_failure.dart';
import 'connection_controller.dart';

/// Ephemeral state of the connection form: whether a test is in flight and the
/// most recent failure to display. Field text lives in the widget's
/// controllers; all decision logic lives here or in the data layer.
class ConnectFormState {
  const ConnectFormState({this.submitting = false, this.failure});

  final bool submitting;
  final ConnectionFailure? failure;

  ConnectFormState copyWith({
    bool? submitting,
    ConnectionFailure? failure,
    bool clearFailure = false,
  }) {
    return ConnectFormState(
      submitting: submitting ?? this.submitting,
      failure: clearFailure ? null : (failure ?? this.failure),
    );
  }
}

final connectFormControllerProvider =
    NotifierProvider<ConnectFormController, ConnectFormState>(
      ConnectFormController.new,
    );

class ConnectFormController extends Notifier<ConnectFormState> {
  @override
  ConnectFormState build() => const ConnectFormState();

  /// Flags locally-invalid URL input without contacting the server.
  void showInvalidUrl() {
    state = state.copyWith(
      submitting: false,
      failure: ConnectionFailure.invalidUrl,
    );
  }

  /// Clears any displayed failure (e.g. when the user edits a field).
  void clearFailure() {
    if (state.failure != null) state = state.copyWith(clearFailure: true);
  }

  /// Runs the connection test. Returns `true` on success.
  ///
  /// On failure the message is stored for display and nothing is persisted —
  /// persistence happens inside the repository only on success.
  Future<bool> submit(ConnectionCredentials credentials) async {
    state = state.copyWith(submitting: true, clearFailure: true);
    try {
      final result = await ref
          .read(connectionControllerProvider.notifier)
          .connect(credentials);

      switch (result) {
        case ConnectSuccess():
          state = state.copyWith(clearFailure: true);
          return true;
        case ConnectFailed(:final failure):
          state = state.copyWith(failure: failure);
          return false;
      }
    } catch (_) {
      // Any unexpected error (e.g. a secure-storage platform failure) must
      // surface as a visible failure rather than leaving the form stuck in
      // the submitting state. Details are deliberately not logged.
      state = state.copyWith(failure: ConnectionFailure.unknown);
      return false;
    } finally {
      // Guarantees the spinner always resolves, whatever the outcome.
      state = state.copyWith(submitting: false);
    }
  }
}
