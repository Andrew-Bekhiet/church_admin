import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_field_error.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreFieldError', () {
    test('a field error with no fields names no field and no problem', () {
      expect(
        CoreFieldError.fromJson(const {}),
        const CoreFieldError(field: '', problems: []),
      );
    });

    test('problems that are not a list read as none', () {
      final error = CoreFieldError.fromJson(const {
        'field': 'effective_date',
        'problems': 'too early',
      });

      expect(error.problems, isEmpty);
    });
  });
}
