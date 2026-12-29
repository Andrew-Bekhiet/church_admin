import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_manager.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_session_storage.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class FakeCoreReply {
  final int statusCode;
  final Object? body;
  final Map<String, String> headers;
  final bool isOffline;

  const FakeCoreReply(
    this.statusCode, [
    this.body,
    this.headers = const {},
  ]) : isOffline = false;

  const FakeCoreReply.offline()
    : statusCode = 0,
      body = null,
      headers = const {},
      isOffline = true;

  factory FakeCoreReply.error(
    int statusCode,
    String code, {
    Map<String, Object?> details = const {},
    String? requestId,
    Map<String, String> headers = const {},
  }) => FakeCoreReply(statusCode, {
    'error': {'code': code, 'message': code, 'details': details},
    'request_id': ?requestId,
  }, headers);

  ResponseBody toResponseBody() => ResponseBody.fromString(
    body == null ? '' : jsonEncode(body),
    statusCode,
    headers: {
      if (body != null) Headers.contentTypeHeader: [Headers.jsonContentType],
      for (final MapEntry(:key, :value) in headers.entries) key: [value],
    },
  );
}

class FakeCoreServer implements HttpClientAdapter {
  static final Uri baseUri = Uri.parse('https://core.example.test');

  final List<RequestOptions> requests = [];
  final Map<String, List<FutureOr<FakeCoreReply>>> _repliesByPath = {};

  /// A client that reaches this server as the app's reaches the Core.
  CoreHttpClient get httpClient => CoreHttpClient(
    dio: Dio()..httpClientAdapter = this,
    config: CoreApiConfig(baseUri: baseUri),
  );

  List<RequestOptions> requestsTo(String path) =>
      requests.where((request) => request.uri.path == path).toList();

  void reply(String path, List<FutureOr<FakeCoreReply>> replies) =>
      _repliesByPath[path] = [...replies];

  /// A session manager that reaches this server as the app's reaches the
  /// Core, keeping its tokens in the mocked secure storage unless [storage]
  /// is given.
  CoreSessionManager sessionManager({
    required Future<String?> Function({required bool forceRefresh})
    fetchIdToken,
    required String? Function() currentFirebaseUid,
    CoreSessionStorage? storage,
  }) => CoreSessionManager(
    dio: Dio()..httpClientAdapter = this,
    config: CoreApiConfig(baseUri: baseUri),
    storage:
        storage ?? CoreSessionStorage(storage: const FlutterSecureStorage()),
    fetchIdToken: fetchIdToken,
    currentFirebaseUid: currentFirebaseUid,
  );

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final queued = _repliesByPath[options.uri.path] ?? const [];
    if (queued.isEmpty) {
      throw StateError('No fake reply for ${options.uri.path}');
    }

    final reply = await (queued.length == 1
        ? queued.first
        : queued.removeAt(0));
    if (reply.isOffline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Offline',
      );
    }

    return reply.toResponseBody();
  }

  @override
  void close({bool force = false}) {}
}
