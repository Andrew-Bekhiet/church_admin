import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_group.dart';
import 'package:church_admin/src/features/user_management/domain/user_admin_group_kind.dart';

extension UserAdminGroupTitle on UserAdminGroup {
  String titleIn(Translations texts) {
    final titles = texts.userManagement.adminGroups;

    return scope?.name ??
        switch (kind) {
          UserAdminGroupKind.superAdmins => titles.superAdmins,
          UserAdminGroupKind.unscoped => titles.unscoped,
          UserAdminGroupKind.automatedAccounts => titles.automatedAccounts,
          UserAdminGroupKind.service || UserAdminGroupKind.area => '',
        };
  }
}
