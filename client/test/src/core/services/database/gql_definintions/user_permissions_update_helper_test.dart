import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/core/services/database/gql_definintions/user_permissions/user_permissions_update_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserPermissionsUpdateHelper', () {
    const userId = '00000000-0000-0000-0000-00000000000d';

    UserPermissionsUpdateHelper helperFor({
      required Set<UserPermission> oldPermissions,
      required Set<UserPermission> newPermissions,
    }) => UserPermissionsUpdateHelper(
      userId: userId,
      oldPermissions: PermissionsSet.fromSet(oldPermissions),
      newPermissions: PermissionsSet.fromSet(newPermissions),
      oldAdminOn: const [],
      newAdminOn: const [],
    );

    test('granting app maintenance writes only its current name', () {
      final helper = helperFor(
        oldPermissions: {UserPermission.approved},
        newPermissions: {
          UserPermission.approved,
          UserPermission.appMaintenance,
        },
      );

      expect(
        helper.variables.permissionsToInsert.map((row) => row.permission),
        [UserPermission.appMaintenance.name],
      );
    });

    test('taking another permission away revokes only that permission', () {
      final helper = helperFor(
        oldPermissions: {UserPermission.approved, UserPermission.deleteData},
        newPermissions: {UserPermission.approved},
      );

      expect(
        helper.variables.permissionsToDelete,
        [UserPermission.deleteData.name],
      );
    });

    test('changing a scope saves its permission to export attendance', () {
      const saved = AdminOnData(
        permissionId: '00000000-0000-0000-0000-0000000000a1',
        service: Service(
          id: '00000000-0000-0000-0000-0000000000a2',
          name: 'خدمة',
        ),
        serviceAllowExportAttendance: true,
      );

      final helper = UserPermissionsUpdateHelper(
        userId: userId,
        oldPermissions: const PermissionsSet.empty(),
        newPermissions: const PermissionsSet.empty(),
        oldAdminOn: const [saved],
        newAdminOn: [saved.copyWith(serviceAllowEdit: true)],
      );

      expect(
        helper.variables.newAdminOn.single.serviceAllowExportAttendance,
        isTrue,
      );
    });
  });
}
