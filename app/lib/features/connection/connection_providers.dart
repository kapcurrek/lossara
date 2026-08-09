import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/connection/connection_repository.dart';
import '../../data/connection/connection_secure_store.dart';
import '../../data/connection/navidrome_ping_data_source.dart';
import '../../data/connection/salt_generator.dart';

/// Production salt source. Overridden with a deterministic fake in tests.
final saltGeneratorProvider = Provider<SaltGenerator>(
  (ref) => const SecureSaltGenerator(),
);

/// Shared [Dio] instance for connection requests, with conservative timeouts.
final connectionDioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 10),
    ),
  );
  ref.onDispose(dio.close);
  return dio;
});

/// Ping data source. Overridden with a fake adapter in data-source tests.
final pingDataSourceProvider = Provider<PingDataSource>((ref) {
  return NavidromePingDataSource(
    dio: ref.watch(connectionDioProvider),
    saltGenerator: ref.watch(saltGeneratorProvider),
  );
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
