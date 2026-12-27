import 'package:advanced_forms/advanced_forms.dart';
import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PhoneContactField extends StatelessWidget {
  final PhoneContactFormController contact;
  final PhoneContactsFormController form;

  const PhoneContactField({
    required this.contact,
    required this.form,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 4,
      children: [
        AdvancedFieldBuilder<PhoneContactLabel, PhoneContactError>(
          field: contact.label,
          builder: (context, label, _) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 8,
            children: [
              Flexible(
                child: PhoneContactLabelPicker(
                  key: PhoneContactFieldKeys.labelPicker(contact.key),
                  label: label.value,
                  form: form,
                  onChanged: (label) => form.changeLabel(contact, label),
                ),
              ),
              if (contact.canBeMain)
                AdvancedFieldBuilder<bool, PhoneContactError>(
                  field: contact.isMainPhone,
                  builder: (context, isMainPhone, _) => FilterChip(
                    key: PhoneContactFieldKeys.mainChip(contact.key),
                    avatar: isMainPhone.value ? null : const Icon(Symbols.star),
                    label: const Text('أساسي'),
                    selected: isMainPhone.value,
                    onSelected: (_) => form.toggleMain(contact),
                  ),
                ),
            ],
          ),
        ),
        AdvancedTextInput<PhoneContactError>(
          key: PhoneContactFieldKeys.phoneField(contact.key),
          field: contact.phone,
          translateError: (error) => error.message,
          hintText: 'مثال: 01234...',
          prefixIcon: const Icon(Symbols.call),
          suffixIcon: IconButton(
            key: PhoneContactFieldKeys.removeButton(contact.key),
            tooltip: 'حذف الرقم',
            icon: const Icon(Symbols.delete),
            onPressed: () => form.remove(contact),
          ),
          keyboardType: TextInputType.phone,
          autofillHints: const [AutofillHints.telephoneNumber],
        ),
      ],
    );
  }
}

abstract final class PhoneContactFieldKeys extends WidgetKeys {
  static Key phoneField(String contactKey) =>
      ValueKey((PhoneContactFieldKeys, #phoneField, contactKey));
  static Key labelPicker(String contactKey) =>
      ValueKey((PhoneContactFieldKeys, #labelPicker, contactKey));
  static Key mainChip(String contactKey) =>
      ValueKey((PhoneContactFieldKeys, #mainChip, contactKey));
  static Key removeButton(String contactKey) =>
      ValueKey((PhoneContactFieldKeys, #removeButton, contactKey));
}
