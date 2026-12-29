import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/copiable_property_widget.dart';
import 'package:church_admin/src/features/user_management/application/user_form_cubit.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/person_link.dart';
import 'package:church_admin/src/features/user_management/domain/user_draft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class UserIdentityFields extends ConsumerWidget {
  final UserDraft draft;
  final User? existingUser;
  final UserFormCubit cubit;

  const UserIdentityFields({
    required this.draft,
    required this.existingUser,
    required this.cubit,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).userManagement;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          if (draft.person is CreateNewPerson)
            TextFormField(
              key: UserIdentityFieldsKeys.nameField,
              initialValue: draft.name,
              decoration: InputDecoration(labelText: texts.userFields.name),
              onChanged: cubit.setName,
            ),
          if (existingUser?.authId != null)
            CopiablePropertyWidget(texts.userFields.email, draft.email)
          else
            TextFormField(
              key: UserIdentityFieldsKeys.emailField,
              initialValue: draft.email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: texts.userFields.email),
              onChanged: cubit.setEmail,
            ),
          if (existingUser?.authId == null &&
              draft.email.isNotEmpty &&
              ref.read(featureFlagsRepoProvider).enableAccountClaimingByEmail)
            Text(
              texts.identityFields.claimHint,
              style: TextTheme.of(context).bodySmall?.copyWith(
                color: ColorScheme.of(context).onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

abstract final class UserIdentityFieldsKeys extends WidgetKeys {
  static const Key nameField = ValueKey((UserIdentityFieldsKeys, #nameField));
  static const Key emailField = ValueKey((UserIdentityFieldsKeys, #emailField));
}
