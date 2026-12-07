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

    test('a push code this app does not know is still a Core push', () {
      final push = CorePush.tryParse(const {'code': 'coreSomethingNew'});

      expect(push, const CorePush());
    });

    test('an item with no type is a check, an unknown type counts', () {
      final absent = DayItem.fromJson(const {'key': 'prayer_prime'});
      final unknown = DayItem.fromJson(const {
        'key': 'metanoia',
        'type': 'timer',
      });

      expect(absent.isCheck, isTrue);
      expect(unknown.type, CoreItemType.count);
    });

    test('a follower reads his role and what he may do', () {
      final follower = FollowerView.fromJson(const {
        'name': 'أمين الخدمة',
        'role': 'service_leader',
        'permissions': ['view', 'set_rule', 'something_new'],
      });

      expect(follower.role, FollowerRole.serviceLeader);
      expect(follower.permissions, [
        CoreServantPermission.view,
        CoreServantPermission.setRule,
      ]);
    });
  });
}
