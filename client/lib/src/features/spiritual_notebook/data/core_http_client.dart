import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';

class CoreHttpClient {
  final Dio _dio;
  final CoreApiConfig _config;
  final CoreSessionManager _sessionManager;
  final String _appVersion;

  const CoreHttpClient({
    required Dio dio,
    required CoreApiConfig config,
    required CoreSessionManager sessionManager,
    required String appVersion,
  }) : _dio = dio,
       _config = config,
       _sessionManager = sessionManager,
       _appVersion = appVersion;

  Future<Response<T>> request<T>(
    String method,
    String path, {
    Map<String, dynamic>? queryParameters,
    Object? data,
    Map<String, String>? extraHeaders,
    bool allowNotModified = false,
  }) async {
    final uri = _buildUri(path, queryParameters);
    final accessToken = await _sessionManager.validAccessToken();

    try {
      return await _send<T>(
        method: method,
        uri: uri,
        accessToken: accessToken,
        data: data,
        extraHeaders: extraHeaders,
        allowNotModified: allowNotModified,
      );
    } on DioException catch (exception) {
      final mapped = CoreErrorMapper.fromDioException(exception);
      if (mapped is! CoreTokenExpiredException &&
          mapped is! CoreUnauthenticatedException) {
        throw mapped;
      }

      final refreshed = await _sessionManager.refreshAfterUnauthorized(
        accessToken,
      );

      try {
        return await _send<T>(
          method: method,
          uri: uri,
          accessToken: refreshed.accessToken,
          data: data,
          extraHeaders: extraHeaders,
          allowNotModified: allowNotModified,
        );
      } on DioException catch (retryException) {
        throw CoreErrorMapper.fromDioException(retryException);
      }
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

  Future<Response<T>> _send<T>({
    required String method,
    required Uri uri,
    required String accessToken,
    required bool allowNotModified,
    Object? data,
    Map<String, String>? extraHeaders,
  }) => _dio.requestUri<T>(
    uri,
    data: data,
    options: Options(
      method: method,
      contentType: data != null ? Headers.jsonContentType : null,
      headers: {
        'Authorization': 'Bearer $accessToken',
        if (_appVersion.isNotEmpty) 'X-App-Version': _appVersion,
        ...?extraHeaders,
      },
      validateStatus: (status) =>
          status != null &&
          ((status >= 200 && status < 300) ||
              (allowNotModified && status == 304)),
    ),
  );
}
