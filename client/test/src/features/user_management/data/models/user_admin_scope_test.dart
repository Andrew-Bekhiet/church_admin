import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user_admin_scope.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const permissionId = 'permission-id';

  group('the permission to export attendance', () {
    for (final adminOnData in [
      const AdminOnData(
        permissionId: permissionId,
        service: Service(id: 'service', name: 'خدمة'),
        serviceAllowExportAttendance: true,
      ),
      const AdminOnData(
        permissionId: permissionId,
        group: Group(id: 'group', name: 'مجموعة'),
        groupAllowExportAttendance: true,
      ),
    ]) {
      final scope = UserAdminScope.fromAdminOnData(adminOnData);
      final container = scope.object is Service ? 'service' : 'group';

      test('on a $container survives editing another permission', () {
        final edited = scope
            .copyWith(canWriteData: true)
            .toAdminOnData(permissionId: permissionId);

        expect(
          edited.serviceAllowExportAttendance,
          adminOnData.serviceAllowExportAttendance,
        );
        expect(
          edited.groupAllowExportAttendance,
          adminOnData.groupAllowExportAttendance,
        );
      });

      test('on a $container does not come with exporting its data', () {
        final exportsDataOnly = scope
            .copyWith(canExportAttendance: false, canExportData: true)
            .toAdminOnData(permissionId: permissionId);

        expect(
          UserAdminScope.fromAdminOnData(exportsDataOnly).canExportAttendance,
          isFalse,
        );
      });
    }
  });
}
