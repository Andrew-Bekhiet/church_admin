import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('$CoreDio', () {
    test('gives up on a Core that does not connect', () {
      final dio = CoreDio.create();
      addTearDown(dio.close);

      expect(dio.options.connectTimeout, CoreDio.connectTimeout);
    });

    test('gives up on a Core that does not answer', () {
      final dio = CoreDio.create();
      addTearDown(dio.close);

      expect(dio.options.receiveTimeout, CoreDio.receiveTimeout);
    });
  });
}
