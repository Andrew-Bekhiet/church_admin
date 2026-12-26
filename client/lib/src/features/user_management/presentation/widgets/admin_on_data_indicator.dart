import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AdminOnDataIndicator extends StatelessWidget {
  static const double _iconSize = 24;
  static const double _spacing = 2;
  static const int _iconsPerLine = 4;
  static const double _maxLineWidth =
      _iconSize * _iconsPerLine + _spacing * (_iconsPerLine - 1);

  final AdminOnData adminOnData;

  const AdminOnDataIndicator({
    required this.adminOnData,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _maxLineWidth),
      child: Wrap(
        alignment: WrapAlignment.end,
        spacing: _spacing,
        children: [
          if (adminOnData.allowsManagingUsers)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.manageAllUsers,
              ),
              message: 'ادارة وتعديل المستخدمين',
              child: Icon(UserPermission.manageAllUsers.icon),
            ),
          if (adminOnData.allowsWritingRelatedFamilies)
            Tooltip(
              key: AdminOnDataIndicatorKeys.relatedFamilies,
              message: 'رؤية وتعديل عائلات المخدومين',
              child: Icon(ViewableObjectService.I.getDefaultIconFor<Family>()),
            ),
          if (adminOnData.allowsEditing)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.writeAllData,
              ),
              message: 'تعديل البيانات',
              child: Icon(UserPermission.writeAllData.icon),
            ),
          if (adminOnData.allowsExporting)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.exportAllData,
              ),
              message: 'تصدير البيانات',
              child: Icon(UserPermission.exportAllData.icon),
            ),
          if (adminOnData.allowsExportingAttendance)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.exportAllAttendance,
              ),
              message: 'تصدير الحضور',
              child: Icon(UserPermission.exportAllAttendance.icon),
            ),
          if (adminOnData.allowsRecordingAttendance)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.recordAllAttendance,
              ),
              message: 'تسجيل الحضور لجميع المخدومين',
              child: Icon(UserPermission.recordAllAttendance.icon),
            ),
          if (adminOnData.allowsRecordingServantsAttendance)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.recordAllServantsAttendance,
              ),
              message: 'تسجيل الحضور لجميع الخدام',
              child: Icon(UserPermission.recordAllServantsAttendance.icon),
            ),
          Tooltip(
            key: AdminOnDataIndicatorKeys.permissionFor(
              UserPermission.readAllData,
            ),
            message: 'رؤية البيانات',
            child: Icon(UserPermission.readAllData.icon),
          ),
        ],
      ),
    );
  }
}

abstract final class AdminOnDataIndicatorKeys extends WidgetKeys {
  static const Key relatedFamilies = ValueKey((
    AdminOnDataIndicatorKeys,
    #relatedFamilies,
  ));

  static Key permissionFor(UserPermission permission) =>
      ValueKey((AdminOnDataIndicatorKeys, #permissionFor, permission));
}
