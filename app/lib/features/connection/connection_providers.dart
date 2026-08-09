import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/connection/connection_repository.dart';
import '../../data/connection/connection_secure_store.dart';
import '../../data/connection/navidrome_ping_data_source.dart';
import '../../data/connection/salt_generator.dart';
import '../../data/navidrome/navidrome_providers.dart';

/// Production salt source. Overridden with a deterministic fake in tests.
///
/// Consumed by the Navidrome API client (see `navidromeApiClientProvider`),
/// which is the sole owner of request auth construction.
final saltGeneratorProvider = Provider<SaltGenerator>(
  (ref) => const SecureSaltGenerator(),
);

/// Ping data source. Delegates to the Navidrome API client — it builds no HTTP
/// request and constructs no auth parameters itself.
final pingDataSourceProvider = Provider<PingDataSource>((ref) {
  return NavidromePingDataSource(client: ref.watch(navidromeApiClientProvider));
});

/// Secure credential store. Overridden with an in-memory fake in tests.
final connectionStoreProvider = Provider<ConnectionStore>(
  (ref) => SecureConnectionStore(),
);

/// Coordinates verification and persistence for connection setup.
final connectionRepositoryProvider = Provider<ConnectionRepository>((ref) {
  return ConnectionRepository(
    pingDataSource: ref.watch(pingDataSourceProvider),
    store: ref.watch(connectionStoreProvider),
  );
});
