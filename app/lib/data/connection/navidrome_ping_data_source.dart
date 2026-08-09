// Named constructor parameters intentionally initialize private fields; Dart
// forbids named initializing formals (`this._dio`), so an initializer list is
// the only option and `prefer_initializing_formals` is a false positive here.
// ignore_for_file: prefer_initializing_formals

import 'dart:convert';

import 'package:dio/dio.dart';

import '../../domain/connection/connection_failure.dart';
import 'connection_credentials.dart';
import 'salt_generator.dart';
import 'subsonic_auth.dart';

/// Verifies that a Navidrome server is reachable and the credentials are valid.
abstract interface class PingDataSource {
  /// Pings the server. Returns `null` on success, or the mapped
  /// [ConnectionFailure] describing why the attempt failed.
  Future<ConnectionFailure?> ping(ConnectionCredentials credentials);
}

/// Calls the Subsonic `/rest/ping` endpoint using token authentication.
///
/// A fresh salt is generated for every call, so no two requests share a salt
/// or token. Subsonic returns HTTP 200 even on auth failure, so the result is
/// interpreted from `subsonic-response.status` / `error.code`, not the HTTP
/// status. Credentials never appear in logs, errors, or the returned value.
class NavidromePingDataSource implements PingDataSource {
  NavidromePingDataSource({
    required Dio dio,
    required SaltGenerator saltGenerator,
  }) : _dio = dio,
       _saltGenerator = saltGenerator;

  final Dio _dio;
  final SaltGenerator _saltGenerator;

  static const String _apiVersion = '1.16.1';
  static const String _clientName = 'Lossara';

  @override
  Future<ConnectionFailure?> ping(ConnectionCredentials credentials) async {
    final salt = _saltGenerator.nextSalt();
    final token = SubsonicAuth.token(credentials.password, salt);

    try {
      final response = await _dio.get<dynamic>(
        '${credentials.serverUrl}/rest/ping',
        queryParameters: <String, String>{
          'u': credentials.username,
          't': token,
          's': salt,
          'v': _apiVersion,
          'c': _clientName,
          'f': 'json',
        },
      );
      return _interpret(response.data);
    } on DioException catch (error) {
      return _mapTransportError(error);
    }
  }

  /// Maps the decoded Subsonic body to a failure, or `null` for success.
  ConnectionFailure? _interpret(dynamic data) {
    final body = _asJsonMap(data);
    if (body == null) return ConnectionFailure.malformedResponse;

    final response = body['subsonic-response'];
    if (response is! Map) return ConnectionFailure.malformedResponse;

    if (response['status'] == 'ok') return null;

    final error = response['error'];
    final code = error is Map ? error['code'] : null;
    return switch (code) {
      40 => ConnectionFailure.invalidCredentials,
      41 => ConnectionFailure.unsupportedAuth,
      50 => ConnectionFailure.unauthorized,
      _ => ConnectionFailure.unknown,
    };
  }

  Map<String, dynamic>? _asJsonMap(dynamic data) {
    if (data is Map<String, dynamic>) return data;
    if (data is Map) {
      return data.map((key, value) => MapEntry(key.toString(), value));
    }
    if (data is String) {
      try {
        final decoded = jsonDecode(data);
        if (decoded is Map<String, dynamic>) return decoded;
      } catch (_) {
        return null;
      }
    }
    return null;
  }

  ConnectionFailure _mapTransportError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return ConnectionFailure.timeout;
      case DioExceptionType.connectionError:
      case DioExceptionType.badCertificate:
        return ConnectionFailure.unreachableHost;
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        if (statusCode == 401 || statusCode == 403) {
          return ConnectionFailure.unauthorized;
        }
        return ConnectionFailure.unreachableHost;
      case DioExceptionType.cancel:
      case DioExceptionType.unknown:
        return ConnectionFailure.unknown;
    }
  }
}
