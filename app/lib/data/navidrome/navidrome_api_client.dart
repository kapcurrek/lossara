// Named constructor parameters intentionally initialize private fields; Dart
// forbids named initializing formals (`this._dio`), so an initializer list is
// the only option and `prefer_initializing_formals` is a false positive here.
// ignore_for_file: prefer_initializing_formals

import 'dart:convert';

import 'package:dio/dio.dart';

import '../../domain/library/album.dart';
import '../../domain/library/album_detail.dart';
import '../../domain/library/search_results.dart';
import '../../domain/navidrome/api_failure.dart';
import '../connection/connection_credentials.dart';
import '../connection/connection_secure_store.dart';
import '../connection/salt_generator.dart';
import '../connection/subsonic_auth.dart';
import 'album_mapper.dart';
import 'cover_art_uri_builder.dart';
import 'dto/album_dto.dart';
import 'dto/album_list2_dto.dart';
import 'dto/search_result3_dto.dart';
import 'dto/subsonic_response_dto.dart';
import 'search_result_mapper.dart';
import 'song_mapper.dart';
import 'stream_uri_builder.dart';

/// The single boundary through which the app talks to a Navidrome server.
///
/// Every Navidrome request goes through an implementation of this interface;
/// no other code constructs Subsonic auth parameters or calls Dio for a
/// Navidrome endpoint. A fake implementation can replace it in tests.
abstract interface class NavidromeApiClient {
  /// Verifies [credentials] against `/rest/ping`. Returns `null` on success,
  /// or the mapped [ApiFailure] describing why the attempt failed. Used before
  /// credentials are persisted, so the credentials are passed in rather than
  /// read from storage.
  Future<ApiFailure?> ping(ConnectionCredentials credentials);

  /// Fetches albums via `getAlbumList2`, authenticating with the currently
  /// stored credentials. Throws [ApiException] on any failure, including when
  /// no credentials are stored.
  Future<List<Album>> getAlbumList2({
    required String type,
    int size,
    int offset,
  });

  /// Fetches a single album and its tracks via `getAlbum`, authenticating with
  /// the currently stored credentials. Throws [ApiException] on any failure,
  /// including [ApiFailure.notFound] for an unknown [id] and
  /// [ApiFailure.unauthorized] when no credentials are stored.
  Future<AlbumDetail> getAlbum(String id);

  /// Searches artists, albums, and tracks via `search3`, authenticating with the
  /// currently stored credentials. [query] is untrusted external input; it is
  /// passed as a query parameter and encoded by the transport, never
  /// concatenated into the URL. Throws [ApiException] on any failure, including
  /// [ApiFailure.unauthorized] when no credentials are stored.
  Future<SearchResults> search3({
    required String query,
    int artistCount,
    int albumCount,
    int songCount,
  });

  /// Builds a [CoverArtUriBuilder] bound to the currently stored credentials, or
  /// `null` when none are stored. Reads credentials once and captures a single
  /// auth context, so a batch of cover URLs shares one salt/token and stays
  /// stable across widget rebuilds.
  Future<CoverArtUriBuilder?> coverArtUriBuilder();

  /// Builds a [StreamUriBuilder] bound to the currently stored credentials, or
  /// `null` when none are stored. Captures a single auth context for one
  /// playback session so the audio adapter receives a ready-to-play `stream`
  /// URL without constructing Subsonic auth parameters itself.
  Future<StreamUriBuilder?> streamUriBuilder();
}

/// [NavidromeApiClient] backed by Dio and the Subsonic token auth scheme.
///
/// This class is the only owner of Navidrome request construction: it builds
/// `u`, a fresh per-request `s`, the derived `t`, `v`, `c`, and `f` for every
/// call. A fresh salt is generated per request, so no two requests share a salt
/// or token. Subsonic returns HTTP 200 even on auth failure, so success is read
/// from `subsonic-response.status` / `error.code`, not the HTTP status.
/// Credentials, tokens, salts, request URLs, and raw bodies never appear in
/// logs, errors, or return values.
class DioNavidromeApiClient implements NavidromeApiClient {
  DioNavidromeApiClient({
    required Dio dio,
    required SaltGenerator saltGenerator,
    required ConnectionStore store,
  }) : _dio = dio,
       _saltGenerator = saltGenerator,
       _store = store;

  final Dio _dio;
  final SaltGenerator _saltGenerator;
  final ConnectionStore _store;

  static const String _apiVersion = '1.16.1';
  static const String _clientName = 'Lossara';

  @override
  Future<ApiFailure?> ping(ConnectionCredentials credentials) async {
    try {
      await _get('/rest/ping', credentials);
      return null;
    } on ApiException catch (error) {
      return error.failure;
    }
  }

  @override
  Future<List<Album>> getAlbumList2({
    required String type,
    int size = 20,
    int offset = 0,
  }) async {
    final credentials = await _store.read();
    if (credentials == null) {
      throw const ApiException(ApiFailure.unauthorized);
    }

    final response = await _get(
      '/rest/getAlbumList2',
      credentials,
      query: <String, String>{
        'type': type,
        'size': '$size',
        'offset': '$offset',
      },
    );

    final payload = response['albumList2'];
    if (payload is! Map) throw const ApiException(ApiFailure.malformedResponse);

    try {
      final dto = AlbumList2Dto.fromJson(_stringKeyed(payload));
      return mapAlbumList2(dto);
    } catch (_) {
      throw const ApiException(ApiFailure.malformedResponse);
    }
  }

  @override
  Future<AlbumDetail> getAlbum(String id) async {
    final credentials = await _store.read();
    if (credentials == null) {
      throw const ApiException(ApiFailure.unauthorized);
    }

    final response = await _get(
      '/rest/getAlbum',
      credentials,
      query: <String, String>{'id': id},
    );

    final payload = response['album'];
    if (payload is! Map) throw const ApiException(ApiFailure.malformedResponse);

    try {
      final dto = AlbumDetailDto.fromJson(_stringKeyed(payload));
      return dto.toDomain();
    } catch (_) {
      throw const ApiException(ApiFailure.malformedResponse);
    }
  }

  @override
  Future<SearchResults> search3({
    required String query,
    int artistCount = 20,
    int albumCount = 20,
    int songCount = 20,
  }) async {
    final credentials = await _store.read();
    if (credentials == null) {
      throw const ApiException(ApiFailure.unauthorized);
    }

    final response = await _get(
      '/rest/search3',
      credentials,
      query: <String, String>{
        'query': query,
        'artistCount': '$artistCount',
        'albumCount': '$albumCount',
        'songCount': '$songCount',
      },
    );

    final payload = response['searchResult3'];
    // An `ok` response with no `searchResult3` (or an empty object) means the
    // query simply matched nothing — that is a successful empty result, not a
    // malformed body.
    if (payload == null) return SearchResults.empty;
    if (payload is! Map) throw const ApiException(ApiFailure.malformedResponse);

    try {
      final dto = SearchResult3Dto.fromJson(_stringKeyed(payload));
      return mapSearchResult3(dto);
    } catch (_) {
      throw const ApiException(ApiFailure.malformedResponse);
    }
  }

  @override
  Future<CoverArtUriBuilder?> coverArtUriBuilder() async {
    final credentials = await _store.read();
    if (credentials == null) return null;

    final salt = _saltGenerator.nextSalt();
    return CoverArtUriBuilder(
      serverUrl: credentials.serverUrl,
      authQuery: _authQuery(credentials, salt),
    );
  }

  @override
  Future<StreamUriBuilder?> streamUriBuilder() async {
    final credentials = await _store.read();
    if (credentials == null) return null;

    final salt = _saltGenerator.nextSalt();
    return StreamUriBuilder(
      serverUrl: credentials.serverUrl,
      authQuery: _authQuery(credentials, salt),
    );
  }

  /// The shared Subsonic auth parameters (`u`, `t`, `s`, `v`, `c`) for a single
  /// request or cover-art batch. `f` is added only by JSON endpoints; binary
  /// endpoints such as `getCoverArt` omit it.
  Map<String, String> _authQuery(
    ConnectionCredentials credentials,
    String salt,
  ) {
    return <String, String>{
      'u': credentials.username,
      't': SubsonicAuth.token(credentials.password, salt),
      's': salt,
      'v': _apiVersion,
      'c': _clientName,
    };
  }

  /// Performs an authenticated GET and returns the decoded `subsonic-response`
  /// map on success. Throws [ApiException] on transport failure, a malformed
  /// body, or a non-`ok` Subsonic status.
  Future<Map<String, dynamic>> _get(
    String path,
    ConnectionCredentials credentials, {
    Map<String, String> query = const {},
  }) async {
    final salt = _saltGenerator.nextSalt();

    final Response<dynamic> response;
    try {
      response = await _dio.get<dynamic>(
        '${credentials.serverUrl}$path',
        queryParameters: <String, String>{
          ..._authQuery(credentials, salt),
          'f': 'json',
          ...query,
        },
      );
    } on DioException catch (error) {
      throw ApiException(_mapTransportError(error));
    }

    final body = _asJsonMap(response.data);
    if (body == null) throw const ApiException(ApiFailure.malformedResponse);

    final envelope = body['subsonic-response'];
    if (envelope is! Map) {
      throw const ApiException(ApiFailure.malformedResponse);
    }
    final subMap = _stringKeyed(envelope);

    final SubsonicResponseDto parsed;
    try {
      parsed = SubsonicResponseDto.fromJson(subMap);
    } catch (_) {
      throw const ApiException(ApiFailure.malformedResponse);
    }

    if (parsed.status == 'ok') return subMap;
    throw ApiException(_mapProtocolError(parsed.error?.code));
  }

  /// Maps a Subsonic `error.code` (only reachable on a non-`ok` status).
  ApiFailure _mapProtocolError(int? code) => switch (code) {
    40 => ApiFailure.invalidCredentials,
    41 => ApiFailure.unsupportedAuth,
    50 => ApiFailure.unauthorized,
    70 => ApiFailure.notFound,
    _ => ApiFailure.unknown,
  };

  ApiFailure _mapTransportError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ApiFailure.timeout;
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
        return ApiFailure.network;
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401 || statusCode == 403) {
          return ApiFailure.unauthorized;
        }
        if (statusCode == 404) return ApiFailure.notFound;
        return ApiFailure.network;
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return ApiFailure.unknown;
    }
  }

  Map<String, dynamic>? _asJsonMap(dynamic data) {
    if (data is Map) return _stringKeyed(data);
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map) return _stringKeyed(decoded);
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  Map<String, dynamic> _stringKeyed(Map<dynamic, dynamic> map) =>
      map.map((key, value) => MapEntry(key.toString(), value));
}
