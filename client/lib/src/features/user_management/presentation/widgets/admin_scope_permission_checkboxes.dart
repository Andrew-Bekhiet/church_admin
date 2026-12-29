import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AdminScopePermissionCheckboxes extends StatelessWidget {
  final UserAdminScope userAdminScope;
  final String objectLabel;
  final bool canGiveAttendanceExport;
  final void Function(UserAdminScope) onChanged;

  const AdminScopePermissionCheckboxes({
    required this.userAdminScope,
    required this.objectLabel,
    required this.canGiveAttendanceExport,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          key: AdminScopePermissionCheckboxesKeys.manageUsersCheckbox,
          dense: true,
          enabled: userAdminScope.canWriteData,
          secondary: Icon(UserPermission.manageAllUsers.icon),
          title: const Text('ادارة المستخدمين'),
          subtitle: Text(
            'السماح بإضافة وتعديل وحذف المستخدمين في نفس ال$objectLabel',
          ),
          value: userAdminScope.canManageUsers,
          onChanged: (value) =>
              onChanged(userAdminScope.copyWith(canManageUsers: value)),
        ),
        CheckboxListTile(
          key: AdminScopePermissionCheckboxesKeys.writeDataCheckbox,
          dense: true,
          secondary: Icon(UserPermission.writeAllData.icon),
          title: const Text('تعديل البيانات'),
          subtitle: Text('السماح بتعديل جميع البيانات داخل ال$objectLabel'),
          value: userAdminScope.canWriteData,
          onChanged: (value) =>
              onChanged(userAdminScope.copyWith(canWriteData: value)),
        ),
        if (userAdminScope.object case Service() || Group())
          CheckboxListTile(
            dense: true,
            secondary: Icon(UserPermission.recordAllAttendance.icon),
            title: const Text('تسجيل الحضور لجميع المخدومين'),
            subtitle: Text(
              'السماح بتسجيل الحضور لجميع المخدومين في ال$objectLabel',
            ),
            value: userAdminScope.canRecordAttendance,
            onChanged: (value) =>
                onChanged(userAdminScope.copyWith(canRecordAttendance: value)),
          ),
        if (userAdminScope.object case Service() || Group())
          CheckboxListTile(
            dense: true,
            secondary: Icon(UserPermission.recordAllServantsAttendance.icon),
            title: const Text('تسجيل الحضور لجميع الخدام'),
            subtitle: Text(
              'السماح بتسجيل الحضور لجميع الخدام في ال$objectLabel',
            ),
            value: userAdminScope.canRecordServantsAttendance,
            onChanged: (value) => onChanged(
              userAdminScope.copyWith(canRecordServantsAttendance: value),
            ),
          ),
        CheckboxListTile(
          dense: true,
          secondary: Icon(UserPermission.exportAllData.icon),
          title: const Text('تصدير البيانات'),
          subtitle: Text('السماح بتصدير جميع البيانات داخل ال$objectLabel'),
          value: userAdminScope.canExportData,
          onChanged: (value) =>
              onChanged(userAdminScope.copyWith(canExportData: value)),
        ),
        if (userAdminScope.object case Service() || Group())
          CheckboxListTile(
            key: AdminScopePermissionCheckboxesKeys.exportAttendanceCheckbox,
            dense: true,
            enabled:
                canGiveAttendanceExport ||
                (userAdminScope.canExportAttendance ?? false),
            secondary: Icon(UserPermission.exportAllAttendance.icon),
            title: const Text('تصدير الحضور'),
            subtitle: Text(
              'السماح بتصدير حضور المخدومين والخدام في ال$objectLabel',
            ),
            value: userAdminScope.canExportAttendance,
            onChanged: (value) =>
                onChanged(userAdminScope.copyWith(canExportAttendance: value)),
          ),
        if (userAdminScope.object case Service() || Group())
          CheckboxListTile(
            dense: true,
            secondary: Icon(
              ViewableObjectService.I.getDefaultIconFor<Family>(),
            ),
            title: const Text('رؤية وتعديل عائلات المخدومين'),
            subtitle: Text(
              'السماح برؤية وتعديل جميع أفراد عائلات المخدومين في ال$objectLabel',
            ),
            value: userAdminScope.canWriteRelatedFamilies,
            onChanged: (value) => onChanged(
              userAdminScope.copyWith(canWriteRelatedFamilies: value),
            ),
          ),
      ],
    );
  }
}

abstract final class AdminScopePermissionCheckboxesKeys extends WidgetKeys {
  static const Key exportAttendanceCheckbox = ValueKey((
    AdminScopePermissionCheckboxesKeys,
    #exportAttendanceCheckbox,
  ));
  static const Key manageUsersCheckbox = ValueKey((
    AdminScopePermissionCheckboxesKeys,
    #manageUsersCheckbox,
  ));
  static const Key writeDataCheckbox = ValueKey((
    AdminScopePermissionCheckboxesKeys,
    #writeDataCheckbox,
  ));
}
