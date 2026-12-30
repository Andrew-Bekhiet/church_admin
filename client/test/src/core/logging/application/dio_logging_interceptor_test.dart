import 'package:church_admin/src/core/logging/application/dio_logging_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:universal_io/universal_io.dart';

import '../../../fakes/fake_logging_service.dart';

void main() {
  test('a request is logged without the query that can grant access to its '
      'file', () async {
    final logging = FakeLoggingService();
    final dio = Dio()
      ..interceptors.addAll([
        DioLoggingInterceptor(logging),
        InterceptorsWrapper(
          onRequest: (options, handler) =>
              handler.resolve(Response(requestOptions: options)),
        ),
      ]);

    await dio.getUri<void>(
      Uri.parse('https://example.com/exports/file.xlsx?signature=secret'),
    );

    expect(
      logging.configRecords.single.data,
      containsPair('url', 'https://example.com/exports/file.xlsx'),
    );
  });

  Future<Object?> getLoggedErrorForFailedRequest({
    required Object? Function(Uri) createCause,
  }) async {
    final logging = FakeLoggingService();
    final dio = Dio()
      ..interceptors.addAll([
        DioLoggingInterceptor(logging),
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.reject(
            DioException(
              requestOptions: options,
              response: Response(requestOptions: options),
              error: createCause(options.uri),
            ),
            true,
          ),
        ),
      ]);

    await expectLater(
      dio.getUri<void>(
        Uri.parse('https://example.com/exports/file.xlsx?signature=secret'),
      ),
      throwsA(isA<DioException>()),
    );

    return logging.reportedErrors.single.error;
  }

  test('a request that breaks off is logged without the query that can grant '
      'access to its file', () async {
    final loggedError = await getLoggedErrorForFailedRequest(
      createCause: (uri) => HttpException('Connection closed', uri: uri),
    );

    expect(
      '$loggedError',
      'HttpException: Connection closed, '
          'uri = https://example.com/exports/file.xlsx',
    );
  });

  test('a request that fails without a cause is logged without the query that '
      'can grant access to its file', () async {
    final loggedError = await getLoggedErrorForFailedRequest(
      createCause: (_) => null,
    );

    expect(
      loggedError,
      isA<DioException>()
          .having(
            (error) => '${error.requestOptions.uri}',
            'address',
            'https://example.com/exports/file.xlsx',
          )
          .having((error) => error.response, 'response', isNull),
    );
  });
}
