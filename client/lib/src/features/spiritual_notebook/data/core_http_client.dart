import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';

class CoreHttpClient {
  static const int notModified = 304;
  static const int _firstSuccessStatus = 200;
  static const int _firstRedirectStatus = 300;

  /// The path of [segments] under the Core's `/v1`, each segment encoded.
  static String pathOf(List<String> segments) =>
      Uri(pathSegments: ['', 'v1', ...segments]).path;

  final Dio _dio;
  final CoreApiConfig _config;
  final StreamController<CoreForbiddenException> _forbiddenController =
      StreamController.broadcast();

  Stream<CoreForbiddenException> get forbiddenResponses =>
      _forbiddenController.stream;

  CoreHttpClient({required this._dio, required this._config});

  Future<Response<T>> request<T>(
    String method,
    String path, {
    bool allowNotModified = false,
    Map<String, dynamic>? queryParameters,
    Object? data,
    Map<String, String>? extraHeaders,
  }) async {
    try {
      return await _dio.requestUri<T>(
        _buildUri(path, queryParameters),
        data: data,
        options: Options(
          method: method,
          contentType: data != null ? Headers.jsonContentType : null,
          headers: extraHeaders,
          validateStatus: (status) =>
              status != null &&
              ((status >= _firstSuccessStatus &&
                      status < _firstRedirectStatus) ||
                  (allowNotModified && status == notModified)),
        ),
      );
    } on DioException catch (exception) {
      final mapped = CoreErrorMapper.fromDioException(exception);
      if (mapped is CoreForbiddenException) _forbiddenController.add(mapped);
      throw mapped;
    }
  }

  Uri _buildUri(String path, Map<String, dynamic>? queryParameters) {
    final resolved = _config.baseUri.resolve(path);
    if (queryParameters == null || queryParameters.isEmpty) return resolved;

    return resolved.replace(
      queryParameters: {
        for (final entry in queryParameters.entries)
          if (entry.value != null) entry.key: entry.value.toString(),
      },
    );
  }

  void dispose() => unawaited(_forbiddenController.close());
}
