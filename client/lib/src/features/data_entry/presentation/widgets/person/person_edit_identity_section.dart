import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/core/services/current_platform_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/contacts/application/phone_contacts_edit/phone_contacts_form_controller.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_contacts_editor.dart';
import 'package:church_admin/src/features/data_entry/application/person_edit/person_identity_form_controller.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_error.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_date_field.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditIdentitySection extends StatelessWidget {
  final PersonIdentityFormController form;
  final PhoneContactsFormController phones;
  final VoidCallback onImportFromContacts;

  const PersonEditIdentitySection({
    required this.form,
    required this.phones,
    required this.onImportFromContacts,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AdvancedTextInput<PersonEditError>(
            key: PersonEditIdentitySectionKeys.nameField,
            field: form.name,
            translateError: PersonEditError.messageOf,
            labelText: 'الاسم',
            hintText: 'اسم المخدوم',
            keyboardType: TextInputType.name,
            autofillHints: const [AutofillHints.name],
            textCapitalization: TextCapitalization.words,
          ),
        ),
        if (FeatureFlagsRepository.I.enablePersonNationalId)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: AdvancedTextInput<PersonEditError>(
              key: PersonEditIdentitySectionKeys.nationalIdField,
              field: form.nationalId,
              translateError: PersonEditError.messageOf,
              labelText: 'الرقم القومي',
              keyboardType: TextInputType.number,
            ),
          ),
        PhoneContactsEditor(
          form: phones,
          onImportFromContacts:
              CurrentPlatformService.I.isAndroid ||
                  CurrentPlatformService.I.isIOS
              ? onImportFromContacts
              : null,
        ),
        AdvancedDateField<PersonEditError>(
          key: PersonEditIdentitySectionKeys.birthdateField,
          field: form.birthdate,
          label: 'تاريخ الميلاد',
          translateError: PersonEditError.messageOf,
        ),
      ],
    );
  }
}

abstract final class PersonEditIdentitySectionKeys extends WidgetKeys {
  static const Key nameField = ValueKey((
    PersonEditIdentitySectionKeys,
    #nameField,
  ));
  static const Key nationalIdField = ValueKey((
    PersonEditIdentitySectionKeys,
    #nationalIdField,
  ));
  static const Key birthdateField = ValueKey((
    PersonEditIdentitySectionKeys,
    #birthdateField,
  ));
}
