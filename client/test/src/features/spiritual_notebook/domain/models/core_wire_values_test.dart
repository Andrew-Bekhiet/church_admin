import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_push.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_item_def.dart';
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

    test("a profile with a role this version does not know is one's own", () {
      final profile = CoreProfile.fromJson(const {'role': 'mentor'});

      expect(profile.role, CoreProfileRole.self);
    });

    test('a cohort of a kind this version does not know reads as a class', () {
      final cohort = CoreCohort.fromJson(const {'kind': 'family'});

      expect(cohort.kind, CoreCohortKind.classCohort);
    });

    test('a program item without a type is a check', () {
      final item = ProgramItemDef.fromJson(const {'key': 'bible'});

      expect(item.type, CoreItemType.check);
    });

    test('a program item of a type this version does not know counts', () {
      final item = ProgramItemDef.fromJson(const {'type': 'minutes'});

      expect(item.type, CoreItemType.count);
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
