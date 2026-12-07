import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

/// Wire values the Core sends as strings decode tolerantly into enums.
void main() {
  group('Core wire values', () {
    test('a profile keeps the features it knows and drops the rest', () {
      final profile = CoreProfile.fromJson(const {
        'id': 'p-1',
        'role': 'self',
        'features': ['notebook', 'something_new'],
      });

      expect(profile.role, CoreProfileRole.self);
      expect(profile.features, {CoreFeature.notebook});
    });
  });
}
