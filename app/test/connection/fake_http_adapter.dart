import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Builds a canned response (or throws a [DioException]) for a request.
typedef FakeHandler = ResponseBody Function(RequestOptions options);

/// A [Dio] adapter that returns scripted responses without any real network,
/// recording every request so tests can inspect the outgoing query.
class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.handler);

  final FakeHandler handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

/// Convenience for a JSON [ResponseBody] with the given [statusCode].
ResponseBody jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return ResponseBody.fromString(
    jsonEncode(body),
    statusCode,
    headers: {
      Headers.contentTypeHeader: ['application/json; charset=utf-8'],
    },
  );
}

/// A successful Subsonic ping body.
Map<String, dynamic> subsonicOk() => {
  'subsonic-response': {'status': 'ok', 'version': '1.16.1'},
};

/// A failed Subsonic body carrying [code].
Map<String, dynamic> subsonicError(int code) => {
  'subsonic-response': {
    'status': 'failed',
    'version': '1.16.1',
    'error': {'code': code, 'message': 'error'},
  },
};
