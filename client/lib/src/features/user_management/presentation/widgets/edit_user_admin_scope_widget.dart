import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/user_management/data/models/user_admin_scope.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_on_data_indicator.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_scope_action_buttons.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/admin_scope_permission_checkboxes.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/service_admin_scope_fields.dart';
import 'package:material_ui/material_ui.dart';

class EditUserAdminScopeWidget extends StatelessWidget {
  final UserAdminScope userAdminScope;
  final void Function(UserAdminScope) onChanged;
  final void Function()? onDuplicate;
  final void Function() onDelete;

  const EditUserAdminScopeWidget({
    required this.userAdminScope,
    required this.onChanged,
    required this.onDelete,
    this.onDuplicate,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final serviceScopeLabel = switch (userAdminScope) {
      UserAdminScope(object: Service(), :final studyYear, :final gender) =>
        '${studyYear?.name ?? 'جميع السنوات الدراسية'} ${gender.groupLabel} فقط',
      _ => null,
    };

    final objectLabel = switch (userAdminScope) {
      UserAdminScope(object: Area()) => 'منطقة',
      UserAdminScope(object: Service()) => 'خدمة ($serviceScopeLabel)',
      UserAdminScope(object: Group()) => 'مجموعة',
      _ => '',
    };

    return ListTileTheme.merge(
      contentPadding: const EdgeInsets.symmetric(horizontal: 6),
      child: ExpansionTile(
        key: EditUserAdminScopeWidgetKeys.scope(userAdminScope.object.id),
        title: Row(
          children: [
            Expanded(
              child: IgnorePointer(
                child: ViewableObjectWidget(
                  userAdminScope.object,
                  isDense: true,
                  forceShowSecondLine: false,
                  wrapInCard: false,
                  subtitle: serviceScopeLabel != null
                      ? Text(serviceScopeLabel, overflow: TextOverflow.ellipsis)
                      : null,
                ),
              ),
            ),
            AdminOnDataIndicator(
              adminOnData: userAdminScope.toAdminOnData(permissionId: ''),
            ),
          ],
        ),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (userAdminScope.object case Service())
            ServiceAdminScopeFields(
              userAdminScope: userAdminScope,
              onChanged: onChanged,
            ),
          AdminScopePermissionCheckboxes(
            userAdminScope: userAdminScope,
            objectLabel: objectLabel,
            onChanged: onChanged,
          ),
          AdminScopeActionButtons(onDuplicate: onDuplicate, onDelete: onDelete),
        ],
      ),
    );
  }
}

abstract final class EditUserAdminScopeWidgetKeys extends WidgetKeys {
  static Key scope(String objectId) =>
      ValueKey((EditUserAdminScopeWidgetKeys, #scope, objectId));
}
