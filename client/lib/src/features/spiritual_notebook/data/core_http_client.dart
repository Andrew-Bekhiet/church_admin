import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';

class CoreHttpClient {
  final Dio _dio;
  final CoreApiConfig _config;
  final CoreSessionManager _sessionManager;
  final String _appVersion;

  const CoreHttpClient({
    required this._dio,
    required this._config,
    required this._sessionManager,
    required this._appVersion,
  });

  Future<Response<T>> request<T>(
    String method,
    String path, {
    bool allowNotModified = false,
    Map<String, dynamic>? queryParameters,
    Object? data,
    Map<String, String>? extraHeaders,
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

  Future<DayView> getDayAt(String basePath, String day) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      '$basePath/days/$day',
    );

    return DayView.fromJson(response.data ?? const {});
  }

  Future<List<DayRangeItem>> getDayRangeAt(
    String basePath, {
    required String from,
    required String to,
  }) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      '$basePath/days',
      queryParameters: {'from': from, 'to': to},
    );
    final rawItems = response.data?['items'];
    if (rawItems is! List) return const [];

    return rawItems
        .whereType<Map<String, dynamic>>()
        .map(DayRangeItem.fromJson)
        .toList();
  }

  Future<MedalCollection> getMedalsAt(String basePath) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      '$basePath/medals',
    );

    return MedalCollection.fromJson(response.data ?? const {});
  }

  Future<RuleView> getRuleAt(String basePath) async {
    final response = await request<Map<String, dynamic>>(
      'GET',
      '$basePath/rule',
    );

    return RuleView.fromJson(response.data ?? const {});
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
