import 'package:app/data/connection/connection_credentials.dart';
import 'package:app/data/navidrome/cover_art_uri_builder.dart';
import 'package:app/data/navidrome/navidrome_api_client.dart';
import 'package:app/data/navidrome/stream_uri_builder.dart';
import 'package:app/domain/library/album.dart';
import 'package:app/domain/library/album_detail.dart';
import 'package:app/domain/library/search_results.dart';
import 'package:app/domain/navidrome/api_failure.dart';

/// Fake [NavidromeApiClient] for tests that need to replace the client without
/// any real HTTP. Ping returns a preset [ApiFailure] (or `null`); album fetches
/// return a preset list or throw a preset [ApiFailure]. Calls are recorded so
/// tests can assert delegation.
class FakeNavidromeApiClient implements NavidromeApiClient {
  FakeNavidromeApiClient({
    this.pingFailure,
    this.albums = const [],
    this.albumListFailure,
    this.coverArt = const CoverArtUriBuilder(
      serverUrl: 'https://navidrome.test',
      authQuery: {
        'u': 'tester',
        't': 'token',
        's': 'salt',
        'v': '1.16.1',
        'c': 'Lossara',
      },
    ),
  });

  /// Result of [ping]; `null` means success.
  ApiFailure? pingFailure;

  /// Result of [getAlbumList2] when [albumListFailure] is `null`.
  List<Album> albums;

  /// When set, [getAlbumList2] throws `ApiException(albumListFailure)`.
  ApiFailure? albumListFailure;

  /// Result of [getAlbum] when [albumFailure] is `null`.
  AlbumDetail? album;

  /// When set, [getAlbum] throws `ApiException(albumFailure)`.
  ApiFailure? albumFailure;

  String? lastAlbumId;
  int albumCount = 0;

  /// Result of [coverArtUriBuilder]; `null` simulates no stored connection.
  CoverArtUriBuilder? coverArt;
  int coverArtBuilderCount = 0;

  /// Result of [streamUriBuilder]; `null` simulates no stored connection.
  StreamUriBuilder? stream = const StreamUriBuilder(
    serverUrl: 'https://navidrome.test',
    authQuery: {
      'u': 'tester',
      't': 'token',
      's': 'salt',
      'v': '1.16.1',
      'c': 'Lossara',
    },
  );
  int streamBuilderCount = 0;

  ConnectionCredentials? lastPingCredentials;
  int pingCount = 0;

  String? lastType;
  int? lastSize;
  int? lastOffset;
  int albumListCount = 0;

  /// Result of [search3] when [searchFailure] and [onSearch] are both unset.
  SearchResults searchResults = SearchResults.empty;

  /// When set, [search3] throws `ApiException(searchFailure)`.
  ApiFailure? searchFailure;

  /// Optional per-call override, letting a test control response timing/content
  /// per query (used to exercise stale-response handling).
  Future<SearchResults> Function(String query)? onSearch;

  String? lastQuery;
  int searchCount = 0;

  @override
  Future<ApiFailure?> ping(ConnectionCredentials credentials) async {
    pingCount++;
    lastPingCredentials = credentials;
    return pingFailure;
  }

  @override
  Future<List<Album>> getAlbumList2({
    required String type,
    int size = 20,
    int offset = 0,
  }) async {
    albumListCount++;
    lastType = type;
    lastSize = size;
    lastOffset = offset;
    final failure = albumListFailure;
    if (failure != null) throw ApiException(failure);
    return albums;
  }

  @override
  Future<AlbumDetail> getAlbum(String id) async {
    albumCount++;
    lastAlbumId = id;
    final failure = albumFailure;
    if (failure != null) throw ApiException(failure);
    final detail = album;
    if (detail == null) throw const ApiException(ApiFailure.notFound);
    return detail;
  }

  @override
  Future<SearchResults> search3({
    required String query,
    int artistCount = 20,
    int albumCount = 20,
    int songCount = 20,
  }) async {
    searchCount++;
    lastQuery = query;
    final handler = onSearch;
    if (handler != null) return handler(query);
    final failure = searchFailure;
    if (failure != null) throw ApiException(failure);
    return searchResults;
  }

  @override
  Future<CoverArtUriBuilder?> coverArtUriBuilder() async {
    coverArtBuilderCount++;
    return coverArt;
  }

  @override
  Future<StreamUriBuilder?> streamUriBuilder() async {
    streamBuilderCount++;
    return stream;
  }
}
