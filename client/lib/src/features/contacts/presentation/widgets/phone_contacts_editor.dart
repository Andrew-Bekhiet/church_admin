import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/theming_service.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/contacts/application/phone_contacts_edit/phone_contact_form_controller.dart';
import 'package:church_admin/src/features/contacts/application/phone_contacts_edit/phone_contacts_form_controller.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_error.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_label.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/family_phone_contact_menu_button.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_contact_field.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PhoneContactsEditor extends StatelessWidget {
  final PhoneContactsFormController form;
  final VoidCallback? onImportFromContacts;

  const PhoneContactsEditor({
    required this.form,
    this.onImportFromContacts,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).contacts;
    final theme = Theme.of(context);

    return AdvancedFieldBuilder<
      List<PhoneContactFormController>,
      PhoneContactError
    >(
      field: form.contacts,
      builder: (_, contacts, _) => Card.filled(
        margin: const EdgeInsets.symmetric(vertical: 8),
        color: theme.colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Row(
                spacing: 8,
                children: [
                  Icon(Symbols.contact_phone, color: theme.colorScheme.primary),
                  Text(
                    switch (form) {
                      PersonPhoneContactsFormController() =>
                        texts.editor.personTitle,
                      FamilyPhoneContactsFormController() =>
                        texts.editor.familyTitle,
                    },
                    style: theme.textTheme.titleMedium,
                  ),
                ],
              ),
              if (contacts.value.isEmpty)
                Text(
                  switch (form) {
                    PersonPhoneContactsFormController() =>
                      texts.editor.personEmptyHint,
                    FamilyPhoneContactsFormController() =>
                      texts.editor.familyEmptyHint,
                  },
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              for (final contact in contacts.value)
                PhoneContactField(
                  key: ValueKey(contact.key),
                  contact: contact,
                  form: form,
                ),
              switch (form) {
                PersonPhoneContactsFormController() => Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        key: PhoneContactsEditorKeys.addButton,
                        style: theme.filledTonalButtonStyleWorkaround,
                        icon: const Icon(Symbols.add),
                        label: Text(texts.editor.addNumber),
                        onPressed: () =>
                            form.add(const FreePhoneContactLabel(null)),
                      ),
                    ),
                    Expanded(
                      child: FamilyPhoneContactMenuButton(
                        form: form,
                        label: texts.editor.addFamilyNumberFromPerson,
                      ),
                    ),
                  ],
                ),
                FamilyPhoneContactsFormController() =>
                  FamilyPhoneContactMenuButton(
                    form: form,
                    label: texts.editor.addFamilyNumber,
                  ),
              },
              if (onImportFromContacts != null)
                OutlinedButton.icon(
                  key: PhoneContactsEditorKeys.importButton,
                  icon: const Icon(Symbols.contacts),
                  label: Text(texts.editor.importFromContacts),
                  onPressed: onImportFromContacts,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class PhoneContactsEditorKeys extends WidgetKeys {
  static const Key addButton = ValueKey((PhoneContactsEditorKeys, #addButton));
  static const Key importButton = ValueKey((
    PhoneContactsEditorKeys,
    #importButton,
  ));
}
