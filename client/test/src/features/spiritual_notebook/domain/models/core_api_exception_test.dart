import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final (what, error, refused) in const [
    ('a failed check', CoreValidationException(fields: [], message: ''), true),
    ('a conflict', CoreConflictException(message: ''), true),
    ('something gone', CoreNotFoundException(message: ''), true),
    ('a right that is missing', CoreForbiddenException(message: ''), true),
    ('a feature that is off', CoreFeatureDisabledException(message: ''), false),
    ('a lost answer', CoreNetworkException(message: ''), false),
  ]) {
    test('$what is a refusal: $refused', () {
      expect(error.isRefusal, refused);
    });
  }
}
