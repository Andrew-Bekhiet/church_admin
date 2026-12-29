import 'package:church_admin/church_admin.dart';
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

  test('a failed request is logged without the query that can grant access to '
      'its file', () async {
    final logging = FakeLoggingService();
    final dio = Dio()
      ..interceptors.addAll([
        DioLoggingInterceptor(logging),
        InterceptorsWrapper(
          onRequest: (options, handler) => handler.reject(
            DioException(
              requestOptions: options,
              error: HttpException('Connection closed', uri: options.uri),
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

    expect(
      logging.reportedErrors.single.error.toString(),
      'HttpException: Connection closed, '
      'uri = https://example.com/exports/file.xlsx',
    );
  });
}
