import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../navidrome/navidrome_providers.dart';
import 'search_repository.dart';

/// The search repository used by the search feature. Built on the single
/// Navidrome API client; overridden with a fake client in tests.
final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(client: ref.watch(navidromeApiClientProvider));
});
