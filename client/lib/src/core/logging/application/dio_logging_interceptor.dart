import 'dart:async';

import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/core/logging/domain/models/log_record.dart';
import 'package:dio/dio.dart';

class DioLoggingInterceptor extends Interceptor {
  final LoggingService loggingService;

  DioLoggingInterceptor(this.loggingService);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    unawaited(
      loggingService.config(
        LogRecord(
          moduleName: 'Dio',
          eventName: 'request',
          data: {
            'method': options.method,
            'url': _formatRequestAddressForLog(options.uri),
            'headers': options.headers,
            'data': options.data,
          },
        ),
      ),
    );

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    unawaited(
      loggingService.error(
        LogRecord(
          moduleName: 'Dio',
          eventName: err.type.name,
          message: err.message,
          data: {'response.data': err.response?.data.toString()},
          error: err.error ?? err,
          stackTrace: err.stackTrace,
        ),
      ),
    );

    handler.next(err);
  }

  String _formatRequestAddressForLog(Uri uri) => Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.port,
    path: uri.path,
  ).toString();
}
