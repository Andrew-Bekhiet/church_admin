import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission_section.dart';

extension UserPermissionSectionHelper on UserPermissionSection {
  String? helperIn(Translations texts) => switch (this) {
    UserPermissionSection.general => null,
    UserPermissionSection.scopeBound =>
      texts.userManagement.permissionSection.scopeBoundHelper,
  };
}
