import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class AdminOnDataIndicator extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).userManagement.adminOnDataIndicator;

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
              message: texts.manageUsers,
              child: Icon(UserPermission.manageAllUsers.icon),
            ),
          if (adminOnData.allowsWritingRelatedFamilies)
            Tooltip(
              key: AdminOnDataIndicatorKeys.relatedFamilies,
              message: texts.writeRelatedFamilies,
              child: Icon(
                ref
                    .read(viewableObjectServiceProvider)
                    .getDefaultIconFor<Family>(),
              ),
            ),
          if (adminOnData.allowsEditing)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.writeAllData,
              ),
              message: texts.edit,
              child: Icon(UserPermission.writeAllData.icon),
            ),
          if (adminOnData.allowsExporting)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.exportAllData,
              ),
              message: texts.export,
              child: Icon(UserPermission.exportAllData.icon),
            ),
          if (adminOnData.allowsExportingAttendance)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.exportAllAttendance,
              ),
              message: texts.exportAttendance,
              child: Icon(UserPermission.exportAllAttendance.icon),
            ),
          if (adminOnData.allowsRecordingAttendance)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.recordAllAttendance,
              ),
              message: texts.recordAttendance,
              child: Icon(UserPermission.recordAllAttendance.icon),
            ),
          if (adminOnData.allowsRecordingServantsAttendance)
            Tooltip(
              key: AdminOnDataIndicatorKeys.permissionFor(
                UserPermission.recordAllServantsAttendance,
              ),
              message: texts.recordServantsAttendance,
              child: Icon(UserPermission.recordAllServantsAttendance.icon),
            ),
          Tooltip(
            key: AdminOnDataIndicatorKeys.permissionFor(
              UserPermission.readAllData,
            ),
            message: texts.read,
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
