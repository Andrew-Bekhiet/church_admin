import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:church_admin/src/core/logging/domain/models/logging_level.dart';
import 'package:clock/clock.dart';
import 'package:dio/dio.dart';

/// Logs a Core call by its method, path, status, duration and request id.
///
/// Never logs headers, query parameters or bodies: they carry the bearer
/// token, the Firebase ID token, the refresh token and the servant's
/// writings, none of which may reach a log.
class CoreLoggingInterceptor extends Interceptor {
  static const String _moduleName = 'CoreApi';
  static const String _startedAtKey = 'coreLoggingStartedAt';
  static const String _requestIdHeader = 'x-request-id';

  final LoggingService _loggingService;

  CoreLoggingInterceptor({required this._loggingService});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra[_startedAtKey] = clock.now();
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    unawaited(
      _loggingService.log(
        LoggingLevel.config,
        LogRecord(
          moduleName: _moduleName,
          eventName: 'response',
          data: _summaryOf(response.requestOptions, response),
        ),
      ),
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    unawaited(
      _loggingService.log(
        LoggingLevel.warning,
        LogRecord(
          moduleName: _moduleName,
          eventName: err.type.name,
          data: _summaryOf(err.requestOptions, err.response),
        ),
      ),
    );
    handler.next(err);
  }

  Map<String, Object?> _summaryOf(
    RequestOptions options,
    Response<dynamic>? response,
  ) {
    final startedAt = options.extra[_startedAtKey];

    return {
      'method': options.method,
      'path': options.uri.path,
      'status': response?.statusCode,
      if (startedAt is DateTime)
        'durationMs': clock.now().difference(startedAt).inMilliseconds,
      'requestId': response?.headers.value(_requestIdHeader),
    };
  }
}
