import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:dio/dio.dart';

class CoreHttpClient {
  static const int _notModified = 304;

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
              ((status >= 200 && status < 300) ||
                  (allowNotModified && status == _notModified)),
        ),
      );
    } on DioException catch (exception) {
      final mapped = CoreErrorMapper.fromDioException(exception);
      if (mapped is CoreForbiddenException) _forbiddenController.add(mapped);
      throw mapped;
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

  void dispose() => unawaited(_forbiddenController.close());
}
