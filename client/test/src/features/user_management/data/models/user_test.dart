import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_admin_scope.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/data/models/user_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('User.fromJson', () {
    test('skips a permission name this app version does not know and keeps '
        'the known ones', () {
      final user = User.fromJson({
        'uid': 'uid',
        'name': 'servant',
        'permissions': [
          {'permission': UserPermission.approved.name},
          const {'permission': 'permissionAddedByANewerAppVersion'},
          {'permission': UserPermission.readAllData.name},
        ],
      });

      expect(
        user.permissions,
        unorderedEquals({
          UserPermission.approved,
          UserPermission.readAllData,
        }),
      );
    });
  });

  group('User.fromJson user type', () {
    User userOfType(String? storedName) => User.fromJson({
      'uid': 'uid',
      'name': 'account',
      'userType': ?storedName,
    });

    test('reads the fingerprint bot from its stored name', () {
      expect(userOfType('fingerprint_bot').userType, UserType.fingerprintBot);
    });

    test('reads the maintenance bot from its stored name', () {
      expect(userOfType('maintenance_bot').userType, UserType.maintenanceBot);
    });

    test('reads a human from its stored name', () {
      expect(userOfType('human').userType, UserType.human);
    });

    test('treats a type this app version does not know as non-human', () {
      expect(
        userOfType('typeAddedByANewerAppVersion').userType.isHuman,
        isFalse,
      );
    });

    test('treats a user fetched without a type as human', () {
      expect(userOfType(null).userType, UserType.human);
    });
  });

  group('giving the permission to export attendance', () {
    const service = Service(id: 'service', name: 'خدمة');
    const group = Group(id: 'group', name: 'مجموعة');
    final second = StudyYear(order: 2, name: 'ثانية ابتدائي');
    final third = StudyYear(order: 3, name: 'ثالثة ابتدائي');
    const ownService = AdminOnData(
      permissionId: 'own',
      service: service,
      serviceAdminOnUsers: true,
      serviceAllowExportAttendance: true,
    );
    const ownGroup = AdminOnData(
      permissionId: 'own',
      group: group,
      groupAdminOnUsers: true,
      groupAllowExportAttendance: true,
    );
    const wholeService = AdminOnData(permissionId: 'given', service: service);
    const givenGroup = AdminOnData(permissionId: 'given', group: group);

    for (final (description, own, given, canGive) in [
      ('in the same service is allowed', ownService, wholeService, true),
      ('in the same group is allowed', ownGroup, givenGroup, true),
      (
        'in another service is refused',
        ownService,
        const AdminOnData(
          permissionId: 'given',
          service: Service(id: 'other', name: 'خدمة أخرى'),
        ),
        false,
      ),
      (
        'in another group is refused',
        ownGroup,
        const AdminOnData(
          permissionId: 'given',
          group: Group(id: 'other', name: 'مجموعة أخرى'),
        ),
        false,
      ),
      (
        'without managing the users there is refused',
        ownService.copyWith(serviceAdminOnUsers: false),
        wholeService,
        false,
      ),
      (
        'without having it there is refused',
        ownService.copyWith(serviceAllowExportAttendance: false),
        wholeService,
        false,
      ),
      (
        'on the only study year managed is allowed',
        ownService.copyWith(serviceStudyYearData: second),
        wholeService.copyWith(serviceStudyYearData: second),
        true,
      ),
      (
        'on another study year is refused',
        ownService.copyWith(serviceStudyYearData: second),
        wholeService.copyWith(serviceStudyYearData: third),
        false,
      ),
      (
        'on every study year is refused to a manager of one',
        ownService.copyWith(serviceStudyYearData: second),
        wholeService,
        false,
      ),
      (
        'on boys and girls is refused to a manager of girls',
        ownService.copyWith(serviceGender: Gender.female),
        wholeService,
        false,
      ),
    ]) {
      test(description, () {
        final manager = User(uid: 'manager', name: 'أمين', adminOn: [own]);

        expect(
          manager.canGiveAttendanceExportOn(
            UserAdminScope.fromAdminOnData(given),
          ),
          canGive,
        );
      });
    }

    test('anywhere is allowed to a manager of all users', () {
      const manager = User(
        uid: 'manager',
        name: 'أمين',
        permissions: PermissionsSet.fromSet({UserPermission.manageAllUsers}),
      );

      expect(
        manager.canGiveAttendanceExportOn(
          UserAdminScope.fromAdminOnData(wholeService),
        ),
        isTrue,
      );
    });
  });

  group('User.canEditObject for users', () {
    const manager = User(
      uid: 'manager',
      name: 'manager',
      permissions: PermissionsSet.fromSet({
        UserPermission.approved,
        UserPermission.readAllData,
        UserPermission.writeAllData,
      }),
    );

    test('a user who may edit all data cannot edit a non-human user', () {
      const bot = User(
        uid: 'bot',
        name: 'bot',
        userType: UserType.fingerprintBot,
        currentUserCanManageThisUser: true,
      );

      expect(manager.canEditObject(bot), isFalse);
    });

    test('a user who may edit all data can edit a human user', () {
      const servant = User(uid: 'servant', name: 'servant');

      expect(manager.canEditObject(servant), isTrue);
    });
  });

  group('User.canManageFingerprintIdsOf', () {
    final editablePerson = Person(id: 'p', name: 'p', userCanEdit: true);
    final readOnlyPerson = Person(id: 'p', name: 'p');

    User userWith(Set<UserPermission> permissions) => User(
      uid: 'uid',
      name: 'servant',
      permissions: PermissionsSet.fromSet(permissions),
    );

    test('allows a holder of the permission on a person they can edit', () {
      final user = userWith({UserPermission.manageFingerprintIds});

      expect(user.canManageFingerprintIdsOf(editablePerson), isTrue);
    });

    test('refuses a holder of the permission on a person they cannot edit', () {
      final user = userWith({UserPermission.manageFingerprintIds});

      expect(user.canManageFingerprintIdsOf(readOnlyPerson), isFalse);
    });

    test('a holder of manageFingerprintIds who may edit all data can manage '
        'a person not marked editable', () {
      final user = userWith({
        UserPermission.manageFingerprintIds,
        UserPermission.writeAllData,
      });

      expect(user.canManageFingerprintIdsOf(readOnlyPerson), isTrue);
    });

    test('refuses a user without the permission on a person they can edit', () {
      final user = userWith({UserPermission.approved});

      expect(user.canManageFingerprintIdsOf(editablePerson), isFalse);
    });
  });

  group('User.canChangeDataCheck', () {
    const editableFamily = Family(
      id: 'family',
      name: 'family',
      userCanEdit: true,
    );
    const readOnlyFamily = Family(id: 'family', name: 'family');

    User userWith(Set<UserPermission> permissions) => User(
      uid: 'uid',
      name: 'servant',
      permissions: PermissionsSet.fromSet(permissions),
    );

    test('a user holding the data checks permission who can edit the family '
        'can change its data check', () {
      final user = userWith({
        UserPermission.approved,
        UserPermission.changeDataChecks,
      });

      expect(user.canChangeDataCheck(editableFamily), isTrue);
    });

    test('a user who can edit the family but lacks the data checks permission '
        'cannot change its data check', () {
      final user = userWith({
        UserPermission.approved,
        UserPermission.readAllData,
        UserPermission.writeAllData,
      });

      expect(user.canChangeDataCheck(editableFamily), isFalse);
    });

    test('a user holding the data checks permission who cannot edit the family '
        'cannot change its data check', () {
      final user = userWith({
        UserPermission.approved,
        UserPermission.changeDataChecks,
      });

      expect(user.canChangeDataCheck(readOnlyFamily), isFalse);
    });
  });
}
