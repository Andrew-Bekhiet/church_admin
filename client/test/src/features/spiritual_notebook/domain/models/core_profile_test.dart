import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreProfile', () {
    test('reads every field of the profile the Core answers', () {
      final profile = CoreProfile.fromJson(const {
        'id': 'profile-1',
        'display_name': 'خادم تجريبي',
        'stage': 'servant',
        'role': 'guardian',
        'program_id': 'program-1',
        'features': ['notebook', 'library'],
        'pin_protected': true,
      });

      expect(
        profile,
        const CoreProfile(
          id: 'profile-1',
          displayName: 'خادم تجريبي',
          stage: 'servant',
          role: CoreProfileRole.guardian,
          programId: 'program-1',
          features: {CoreFeature.notebook, CoreFeature.library},
          pinProtected: true,
        ),
      );
    });

    test("a profile the Core answers with no fields is one's own, with no "
        'feature and no PIN', () {
      expect(
        CoreProfile.fromJson(const {}),
        const CoreProfile(
          id: '',
          displayName: '',
          role: CoreProfileRole.self,
          features: {},
          pinProtected: false,
        ),
      );
    });

    test('features that are not a list read as none', () {
      final profile = CoreProfile.fromJson(const {'features': 'notebook'});

      expect(profile.features, isEmpty);
    });
  });
}
