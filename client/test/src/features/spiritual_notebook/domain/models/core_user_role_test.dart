import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/data/models/user_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('$CoreUserRole', () {
    const service = Service(id: 'service-1', name: 'ابتدائي');
    const otherService = Service(id: 'service-2', name: 'إعدادي');
    const group = Group(id: 'group-1', name: 'كورال');

    final serviceCohort = _RoleFixtures.cohort('svc:${service.id}');
    final classUnderService = _RoleFixtures.cohort(
      'cls:class-1',
      parentRef: serviceCohort.ref,
    );
    final servantsOfService = _RoleFixtures.cohort(
      '${serviceCohort.ref}:servants',
      parentRef: serviceCohort.ref,
      kind: CoreCohortKind.servants,
    );
    final otherServiceCohort = _RoleFixtures.cohort('svc:${otherService.id}');
    final groupCohort = _RoleFixtures.cohort('grp:${group.id}');

    test('holds the priest role with all three church-wide grants', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(
          grants: {
            UserPermission.readAllData,
            UserPermission.writeAllData,
            UserPermission.manageAllUsers,
          },
        ),
      );

      expect(role.isPriest, isTrue);
    });

    test('lets the priest follow the servants of every service', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(
          grants: {
            UserPermission.readAllData,
            UserPermission.writeAllData,
            UserPermission.manageAllUsers,
          },
        ),
      );

      expect(
        role.can(CoreServantPermission.followServants, servantsOfService),
        isTrue,
      );
    });

    for (final (who, follows, grants, leads) in [
      (
        'the priest',
        true,
        {
          UserPermission.readAllData,
          UserPermission.writeAllData,
          UserPermission.manageAllUsers,
        },
        false,
      ),
      ('a leader of the service', true, <UserPermission>{}, true),
      ('a reader of all data', false, {UserPermission.readAllData}, false),
    ]) {
      test('$who ${follows ? 'follows' : 'does not follow'} the servants of '
          'its cohort, and no class as servants', () {
        final role = CoreUserRole.of(
          _RoleFixtures.servant(
            grants: grants,
            adminOn: [
              if (leads)
                const AdminOnData(
                  permissionId: 'permission-1',
                  service: service,
                  serviceAdminOnUsers: true,
                ),
            ],
          ),
        );

        expect(role.canFollowServantsCohort(servantsOfService), follows);
        expect(role.canFollowServantsCohort(serviceCohort), isFalse);
      });
    }

    test('lets a reader of all data view any cohort but not set rules', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(grants: {UserPermission.readAllData}),
      );

      expect(role.permissionsOn(otherServiceCohort), {
        CoreServantPermission.view,
      });
    });

    test('lets a reader and writer of all data set rules on any cohort', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(
          grants: {UserPermission.readAllData, UserPermission.writeAllData},
        ),
      );

      expect(role.permissionsOn(otherServiceCohort), {
        CoreServantPermission.view,
        CoreServantPermission.setRule,
      });
    });

    test('ignores writeAllData without readAllData, as the sync does', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(grants: {UserPermission.writeAllData}),
      );

      expect(role.permissionsOn(otherServiceCohort), isEmpty);
    });

    test('gives a class the permissions of its service', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(
          adminOn: [
            const AdminOnData(
              permissionId: 'permission-1',
              service: service,
              serviceAllowEdit: true,
            ),
          ],
        ),
      );

      expect(role.permissionsOn(classUnderService), {
        CoreServantPermission.view,
        CoreServantPermission.setRule,
      });
    });

    test('gives a servant nothing on a service he is not on', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(
          adminOn: [
            const AdminOnData(permissionId: 'permission-1', service: service),
          ],
        ),
      );

      expect(role.permissionsOn(otherServiceCohort), isEmpty);
    });

    test('lets a service leader follow the servants under his service', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(
          adminOn: [
            const AdminOnData(
              permissionId: 'permission-1',
              service: service,
              serviceAdminOnUsers: true,
            ),
          ],
        ),
      );

      expect(
        role.can(CoreServantPermission.followServants, servantsOfService),
        isTrue,
      );
    });

    test('joins the permissions of two grants on the same group', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(
          adminOn: [
            const AdminOnData(
              permissionId: 'permission-1',
              group: group,
              groupAllowEdit: true,
            ),
            const AdminOnData(
              permissionId: 'permission-2',
              group: group,
              groupAdminOnUsers: true,
            ),
          ],
        ),
      );

      expect(
        role.permissionsOn(groupCohort),
        CoreServantPermission.values.toSet(),
      );
    });

    test('gives an automated account nothing', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(
          grants: {UserPermission.readAllData},
          userType: UserType.values.firstWhere((type) => type.isAutomated),
        ),
      );

      expect(role, CoreUserRole.none);
    });

    test('gives a user who is not approved nothing', () {
      final role = CoreUserRole.of(
        User(
          uid: 'user-1',
          name: 'خادم',
          person: Person(id: 'person-1', name: 'مينا عادل'),
          permissions: const PermissionsSet.fromSet({
            UserPermission.readAllData,
          }),
        ),
      );

      expect(role, CoreUserRole.none);
    });

    test('gives a user without a person nothing', () {
      final role = CoreUserRole.of(
        const User(
          uid: 'user-1',
          name: 'خادم',
          permissions: PermissionsSet.fromSet({
            UserPermission.approved,
            UserPermission.readAllData,
          }),
        ),
      );

      expect(role, CoreUserRole.none);
    });

    test('makes a servant of a user with a grant on one service', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(
          adminOn: [
            const AdminOnData(permissionId: 'scope-1', service: service),
          ],
        ),
      );

      expect(role.isServant, isTrue);
    });

    test('makes a servant of a reader of all data', () {
      final role = CoreUserRole.of(
        _RoleFixtures.servant(grants: {UserPermission.readAllData}),
      );

      expect(role.isServant, isTrue);
    });

    test('makes no servant of a user without any grant', () {
      final role = CoreUserRole.of(_RoleFixtures.servant());

      expect(role.isServant, isFalse);
    });

    for (final (who, user, cohort, may) in [
      (
        'the priest, on a servants cohort',
        _RoleFixtures.servant(
          grants: {
            UserPermission.readAllData,
            UserPermission.writeAllData,
            UserPermission.manageAllUsers,
          },
        ),
        servantsOfService,
        true,
      ),
      (
        'a servant with set_rule on the class, on that class',
        _RoleFixtures.servant(
          adminOn: const [
            AdminOnData(
              permissionId: 'permission-1',
              service: service,
              serviceAllowEdit: true,
            ),
          ],
        ),
        classUnderService,
        true,
      ),
      (
        'a servant without set_rule, on the class',
        _RoleFixtures.servant(
          adminOn: const [
            AdminOnData(permissionId: 'permission-1', service: service),
          ],
        ),
        classUnderService,
        false,
      ),
      (
        'a servant with set_rule who is not the priest, on a servants cohort',
        _RoleFixtures.servant(
          adminOn: const [
            AdminOnData(
              permissionId: 'permission-1',
              service: service,
              serviceAllowEdit: true,
            ),
          ],
        ),
        servantsOfService,
        false,
      ),
    ]) {
      test('$who, may ${may ? '' : 'not '}set a rule and a level', () {
        expect(CoreUserRole.of(user).canSetRuleOf(cohort), may);
      });
    }
  });
}

abstract final class _RoleFixtures {
  static CoreCohort cohort(
    String ref, {
    String? parentRef,
    CoreCohortKind? kind,
  }) => CoreCohort(
    id: 'core-$ref',
    ref: ref,
    name: ref,
    kind: kind ?? CoreCohortKind.classCohort,
    parentRef: parentRef,
    deleted: false,
  );

  static User servant({
    Set<UserPermission> grants = const {},
    List<AdminOnData> adminOn = const [],
    UserType userType = UserType.human,
  }) => User(
    uid: 'user-1',
    name: 'خادم',
    person: Person(id: 'person-1', name: 'مينا عادل'),
    userType: userType,
    adminOn: adminOn,
    permissions: PermissionsSet.fromSet({UserPermission.approved, ...grants}),
  );
}
