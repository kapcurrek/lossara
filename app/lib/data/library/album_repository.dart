// Named constructor parameters intentionally initialize private fields; an
// initializer list keeps the field private, so `prefer_initializing_formals`
// is suppressed here to match the connection data layer.
// ignore_for_file: prefer_initializing_formals

import '../../domain/library/album.dart';
import '../../domain/library/album_detail.dart';
import '../navidrome/cover_art_uri_builder.dart';
import '../navidrome/navidrome_api_client.dart';

/// Application-facing entry point for reading album data.
///
/// UI and feature code depend on this repository, never on [NavidromeApiClient]
/// directly. It exposes domain [Album]s and cover-art URL construction, keeping
/// transport and Subsonic auth details behind the API client.
class AlbumRepository {
  const AlbumRepository({required NavidromeApiClient client})
    : _client = client;

  final NavidromeApiClient _client;

  /// The most recently added albums, newest first. Throws [ApiException] on any
  /// failure (see [NavidromeApiClient.getAlbumList2]).
  Future<List<Album>> recentlyAdded({int size = 24}) {
    return _client.getAlbumList2(type: 'newest', size: size);
  }

  /// A single album with its tracks. Throws [ApiException] on any failure (see
  /// [NavidromeApiClient.getAlbum]).
  Future<AlbumDetail> albumDetail(String id) {
    return _client.getAlbum(id);
  }

  /// A cover-art URL builder bound to the current credentials, or `null` when
  /// no connection is stored.
  Future<CoverArtUriBuilder?> coverArtUriBuilder() {
    return _client.coverArtUriBuilder();
  }
}
