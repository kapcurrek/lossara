import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/connection/connection_providers.dart';
import 'navidrome_api_client.dart';

/// Shared [Dio] instance for all Navidrome requests, with conservative
/// timeouts. This is the only Dio the Navidrome client uses.
final navidromeDioProvider = Provider<Dio>((ref) {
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

/// The single Navidrome API client. Overridden with a fake in tests.
final navidromeApiClientProvider = Provider<NavidromeApiClient>((ref) {
  return DioNavidromeApiClient(
    dio: ref.watch(navidromeDioProvider),
    saltGenerator: ref.watch(saltGeneratorProvider),
    store: ref.watch(connectionStoreProvider),
  );
});
