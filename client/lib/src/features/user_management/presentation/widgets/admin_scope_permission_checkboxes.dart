import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/group.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/user_management/data/models/user_admin_scope.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AdminScopePermissionCheckboxes extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).userManagement;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          key: AdminScopePermissionCheckboxesKeys.manageUsersCheckbox,
          dense: true,
          enabled: userAdminScope.canWriteData,
          secondary: Icon(UserPermission.manageAllUsers.icon),
          title: Text(texts.adminScopePermissions.manageUsersTitle),
          subtitle: Text(
            texts.adminScopePermissions.manageUsersSubtitle(
              objectLabel: objectLabel,
            ),
          ),
          value: userAdminScope.canManageUsers,
          onChanged: (value) =>
              onChanged(userAdminScope.copyWith(canManageUsers: value)),
        ),
        CheckboxListTile(
          key: AdminScopePermissionCheckboxesKeys.writeDataCheckbox,
          dense: true,
          secondary: Icon(UserPermission.writeAllData.icon),
          title: Text(texts.adminScopePermissions.writeDataTitle),
          subtitle: Text(
            texts.adminScopePermissions.writeDataSubtitle(
              objectLabel: objectLabel,
            ),
          ),
          value: userAdminScope.canWriteData,
          onChanged: (value) =>
              onChanged(userAdminScope.copyWith(canWriteData: value)),
        ),
        if (userAdminScope.object case Service() || Group())
          CheckboxListTile(
            dense: true,
            secondary: Icon(UserPermission.recordAllAttendance.icon),
            title: Text(texts.adminScopePermissions.recordAttendanceTitle),
            subtitle: Text(
              texts.adminScopePermissions.recordAttendanceSubtitle(
                objectLabel: objectLabel,
              ),
            ),
            value: userAdminScope.canRecordAttendance,
            onChanged: (value) =>
                onChanged(userAdminScope.copyWith(canRecordAttendance: value)),
          ),
        if (userAdminScope.object case Service() || Group())
          CheckboxListTile(
            dense: true,
            secondary: Icon(UserPermission.recordAllServantsAttendance.icon),
            title: Text(
              texts.adminScopePermissions.recordServantsAttendanceTitle,
            ),
            subtitle: Text(
              texts.adminScopePermissions.recordServantsAttendanceSubtitle(
                objectLabel: objectLabel,
              ),
            ),
            value: userAdminScope.canRecordServantsAttendance,
            onChanged: (value) => onChanged(
              userAdminScope.copyWith(canRecordServantsAttendance: value),
            ),
          ),
        CheckboxListTile(
          dense: true,
          secondary: Icon(UserPermission.exportAllData.icon),
          title: Text(texts.adminScopePermissions.exportTitle),
          subtitle: Text(
            texts.adminScopePermissions.exportSubtitle(
              objectLabel: objectLabel,
            ),
          ),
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
            title: Text(texts.adminScopePermissions.exportAttendanceTitle),
            subtitle: Text(
              texts.adminScopePermissions.exportAttendanceSubtitle(
                objectLabel: objectLabel,
              ),
            ),
            value: userAdminScope.canExportAttendance,
            onChanged: (value) =>
                onChanged(userAdminScope.copyWith(canExportAttendance: value)),
          ),
        if (userAdminScope.object case Service() || Group())
          CheckboxListTile(
            dense: true,
            secondary: Icon(
              ref
                  .read(viewableObjectServiceProvider)
                  .getDefaultIconFor<Family>(),
            ),
            title: Text(texts.adminScopePermissions.writeRelatedFamiliesTitle),
            subtitle: Text(
              texts.adminScopePermissions.writeRelatedFamiliesSubtitle(
                objectLabel: objectLabel,
              ),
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
