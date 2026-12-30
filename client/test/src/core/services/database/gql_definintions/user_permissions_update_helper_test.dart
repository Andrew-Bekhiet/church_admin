import 'package:church_admin/src/core/services/database/gql_definintions/user_permissions/user_permissions_update_helper.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user_admin_scope.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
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

    for (final saved in const [
      AdminOnData(
        permissionId: '00000000-0000-0000-0000-0000000000a1',
        service: Service(
          id: '00000000-0000-0000-0000-0000000000a2',
          name: 'خدمة',
        ),
        serviceAllowExportAttendance: true,
      ),
      AdminOnData(
        permissionId: '00000000-0000-0000-0000-0000000000a1',
        group: Group(
          id: '00000000-0000-0000-0000-0000000000a3',
          name: 'مجموعة',
        ),
        groupAllowExportAttendance: true,
      ),
    ]) {
      final container = saved.service == null ? 'group' : 'service';

      test('changing a scope on a $container saves its permission to export '
          'attendance', () {
        final helper = UserPermissionsUpdateHelper(
          userId: userId,
          oldPermissions: const PermissionsSet.empty(),
          newPermissions: const PermissionsSet.empty(),
          oldAdminOn: [saved],
          newAdminOn: [
            UserAdminScope.fromAdminOnData(saved)
                .copyWith(canWriteData: true)
                .toAdminOnData(permissionId: saved.permissionId),
          ],
        );

        final inserted = helper.variables.newAdminOn.single;
        expect(
          inserted.serviceAllowExportAttendance,
          saved.serviceAllowExportAttendance,
        );
        expect(
          inserted.groupAllowExportAttendance,
          saved.groupAllowExportAttendance,
        );
      });
    }
  });
}
