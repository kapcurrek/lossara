// Named constructor parameters intentionally initialize private fields; an
// initializer list keeps the field private, so `prefer_initializing_formals`
// is suppressed here to match the connection and album data layers.
// ignore_for_file: prefer_initializing_formals

import '../../domain/library/search_results.dart';
import '../navidrome/cover_art_uri_builder.dart';
import '../navidrome/navidrome_api_client.dart';

/// Application-facing entry point for library search.
///
/// UI and feature code depend on this repository, never on [NavidromeApiClient]
/// directly. It exposes domain [SearchResults] and cover-art URL construction,
/// keeping transport and Subsonic auth details behind the API client.
class SearchRepository {
  const SearchRepository({required NavidromeApiClient client})
    : _client = client;

  final NavidromeApiClient _client;

  /// Searches artists, albums, and tracks for [query]. The caller is expected to
  /// pass a non-empty, trimmed query. Throws [ApiException] on any failure (see
  /// [NavidromeApiClient.search3]).
  Future<SearchResults> search(String query) {
    return _client.search3(query: query);
  }

  /// A cover-art URL builder bound to the current credentials, or `null` when
  /// no connection is stored.
  Future<CoverArtUriBuilder?> coverArtUriBuilder() {
    return _client.coverArtUriBuilder();
  }
}
