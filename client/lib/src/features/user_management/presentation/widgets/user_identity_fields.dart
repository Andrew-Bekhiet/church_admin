import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/copiable_property_widget.dart';
import 'package:church_admin/src/features/user_management/application/user_form_cubit.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/domain/person_link.dart';
import 'package:church_admin/src/features/user_management/domain/user_draft.dart';
import 'package:material_ui/material_ui.dart';

class UserIdentityFields extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
              decoration: const InputDecoration(labelText: 'الاسم'),
              onChanged: cubit.setName,
            ),
          if (existingUser?.authId != null)
            CopiablePropertyWidget('البريد الإلكتروني', draft.email)
          else
            TextFormField(
              key: UserIdentityFieldsKeys.emailField,
              initialValue: draft.email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'البريد الإلكتروني'),
              onChanged: cubit.setEmail,
            ),
          if (existingUser?.authId == null &&
              draft.email.isNotEmpty &&
              FeatureFlagsRepository.I.enableAccountClaimingByEmail)
            Text(
              'سيتم ربط هذا الحساب تلقائياً بأول مستخدم يسجل ويؤكد هذا البريد الإلكتروني',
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
