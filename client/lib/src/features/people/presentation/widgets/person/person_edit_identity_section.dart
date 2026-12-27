import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/contacts/application/phone_contacts_edit/phone_contacts_form_controller.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_contacts_editor.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_text_input.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_identity_form_controller.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_error.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

class PersonEditIdentitySection extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Translations.of(context).people;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: AdvancedTextInput<PersonEditError>(
            key: PersonEditIdentitySectionKeys.nameField,
            field: form.name,
            translateError: (error) =>
                Translations.of(context).people.editError(error: error),
            labelText: texts.personFields.name,
            hintText: texts.personEditIdentitySection.nameHint,
            keyboardType: TextInputType.name,
            autofillHints: const [AutofillHints.name],
            textCapitalization: TextCapitalization.words,
          ),
        ),
        if (ref.read(featureFlagsRepoProvider).enablePersonNationalId)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: AdvancedTextInput<PersonEditError>(
              key: PersonEditIdentitySectionKeys.nationalIdField,
              field: form.nationalId,
              translateError: (error) =>
                  Translations.of(context).people.editError(error: error),
              labelText: texts.fields.nationalId,
              keyboardType: TextInputType.number,
            ),
          ),
        PhoneContactsEditor(
          form: phones,
          onImportFromContacts:
              ref.read(currentPlatformServiceProvider).isAndroid ||
                  ref.read(currentPlatformServiceProvider).isIOS
              ? onImportFromContacts
              : null,
        ),
        AdvancedDateField<PersonEditError>(
          key: PersonEditIdentitySectionKeys.birthdateField,
          field: form.birthdate,
          label: texts.personFields.birthdate,
          translateError: (error) =>
              Translations.of(context).people.editError(error: error),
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
