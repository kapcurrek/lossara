import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../navidrome/navidrome_providers.dart';
import 'album_repository.dart';

/// The album repository used by library features. Built on the single Navidrome
/// API client; overridden with a fake client in tests.
final albumRepositoryProvider = Provider<AlbumRepository>((ref) {
  return AlbumRepository(client: ref.watch(navidromeApiClientProvider));
});
