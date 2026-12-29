import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers/auth_providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/user_management/application/user_form_cubit.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission_section.dart';
import 'package:church_admin/src/features/user_management/domain/user_draft.dart';
import 'package:church_admin/src/features/user_management/domain/user_edit_intent.dart';
import 'package:church_admin/src/features/user_management/presentation/utils/user_permission_section_helper.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/edit_admin_on_data_widget.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/permission_check_widget.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/user_identity_fields.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/user_invitation_field.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/user_person_link_field.dart';
import 'package:church_admin/src/features/user_management/presentation/widgets/user_section_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class EditUserForm extends ConsumerWidget {
  final UserEditIntent intent;
  final UserDraft draft;

  const EditUserForm({required this.intent, required this.draft, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).userManagement;
    final theme = Theme.of(context);
    final cubit = context.read<UserFormCubit>();
    final existingUser = switch (intent) {
      UpdateUser(:final user) => user,
      CreateUser() => null,
    };
    final callerPermissions =
        ref.read(authBlocProvider).currentUserData?.permissions ??
        const PermissionsSet.empty();

    return Column(
      spacing: 8,
      children: [
        UserSectionCard(
          icon: Symbols.person,
          title: texts.editUserForm.person,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: UserPersonLinkField(
              person: draft.person,
              allowCreatingNewPerson: intent is CreateUser,
              cubit: cubit,
            ),
          ),
        ),
        UserSectionCard(
          icon: Symbols.account_circle,
          title: texts.editUserForm.account,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: UserIdentityFields(
                  draft: draft,
                  existingUser: existingUser,
                  cubit: cubit,
                ),
              ),
              if (existingUser?.authId == null) ...[
                const Divider(height: 1),
                UserInvitationField(invitation: draft.invitation, cubit: cubit),
              ],
              const Divider(height: 1),
              PermissionCheckWidget(
                permission: UserPermission.approved,
                permissions: draft.permissions,
                onToggle: cubit.togglePermission,
                subtitleText: texts.editUserForm.approvalHint,
              ),
            ],
          ),
        ),
        for (final MapEntry(key: section, value: grantable)
            in callerPermissions.groupedBySection.entries)
          UserSectionCard(
            key: EditUserFormKeys.permissionsSectionFor(section),
            icon: section.icon,
            title: texts.permissionSection.title(section: section),
            helper: section.helperIn(Translations.of(context)),
            child: Column(
              children: [
                for (final permission in grantable)
                  PermissionCheckWidget(
                    key: EditUserFormKeys.permission(permission),
                    permission: permission,
                    permissions: draft.permissions,
                    onToggle: cubit.togglePermission,
                    subtitleText: permission.label,
                  ),
              ],
            ),
          ),
        ListTile(
          leading: const Icon(Symbols.admin_panel_settings),
          title: Text(
            texts.editUserForm.adminOn,
            style: theme.textTheme.titleMedium,
          ),
        ),
        EditAdminOnDataWidget(
          adminOn: draft.adminOn,
          onAdminOnChanged: cubit.setAdminOn,
        ),
        const SizedBox(height: 80),
      ],
    );
  }
}

abstract final class EditUserFormKeys extends WidgetKeys {
  static Key permissionsSectionFor(UserPermissionSection section) =>
      ValueKey((EditUserFormKeys, #permissionsSectionFor, section));
  static Key permission(UserPermission permission) =>
      ValueKey((EditUserFormKeys, #permission, permission));
}
