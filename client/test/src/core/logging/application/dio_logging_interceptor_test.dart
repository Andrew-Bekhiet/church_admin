import 'package:church_admin/src/core/logging/application/dio_logging_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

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
}
