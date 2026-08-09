import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/connection/connection_credentials.dart';
import '../../data/connection/connection_repository.dart';
import '../../domain/connection/connection_status.dart';
import 'connection_providers.dart';

/// App-wide source of truth for the current connection status.
///
/// Built by loading any saved connection from secure storage. Settings reads
/// it to show the connection summary; the connection screen updates it on a
/// successful test.
final connectionControllerProvider =
    AsyncNotifierProvider<ConnectionController, ConnectionStatus>(
      ConnectionController.new,
    );

class ConnectionController extends AsyncNotifier<ConnectionStatus> {
  @override
  Future<ConnectionStatus> build() {
    return ref.read(connectionRepositoryProvider).loadSaved();
  }

  /// Verifies and (on success) persists [credentials], updating global state.
  Future<ConnectResult> connect(ConnectionCredentials credentials) async {
    final result = await ref
        .read(connectionRepositoryProvider)
        .connect(credentials);
    if (result is ConnectSuccess) {
      state = AsyncData(result.status);
    }
    return result;
  }

  /// Clears stored credentials and returns to the disconnected state.
  Future<void> disconnect() async {
    await ref.read(connectionRepositoryProvider).disconnect();
    state = const AsyncData(Disconnected());
  }
}
