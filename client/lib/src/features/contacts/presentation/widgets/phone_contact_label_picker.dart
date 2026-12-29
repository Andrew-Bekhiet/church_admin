import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/contacts/application/family_roles_cubit.dart';
import 'package:church_admin/src/features/contacts/application/phone_contacts_edit/phone_contacts_form_controller.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_label.dart';
import 'package:church_admin/src/features/contacts/presentation/phone_contact_label_text.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_field_name_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PhoneContactLabelPicker extends StatelessWidget {
  final PhoneContactLabel label;
  final PhoneContactsFormController form;
  final ValueChanged<PhoneContactLabel> onChanged;

  const PhoneContactLabelPicker({
    required this.label,
    required this.form,
    required this.onChanged,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).contacts;
    final familyRoles = context.watch<FamilyRolesCubit>().state;

    Future<void> pickCustomName() async {
      final name = await showDialog<Object?>(
        context: context,
        builder: (_) => PhoneFieldNameDialog(
          canDelete: false,
          initialName: switch (label) {
            FreePhoneContactLabel(:final text) => text,
            RolePhoneContactLabel() => null,
          },
        ),
      );
      if (name is String) onChanged(FreePhoneContactLabel(name.trim()));
    }

    final allowsNonRoleLabels = switch (form) {
      PersonPhoneContactsFormController() => true,
      FamilyPhoneContactsFormController() => false,
    };

    return MenuAnchor(
      menuChildren: [
        if (allowsNonRoleLabels)
          MenuItemButton(
            key: PhoneContactLabelPickerKeys.plainItem,
            leadingIcon: const Icon(Symbols.call),
            onPressed: () => onChanged(const FreePhoneContactLabel(null)),
            child: Text(texts.labelPicker.plainItem),
          ),
        for (final role in familyRoles)
          MenuItemButton(
            key: PhoneContactLabelPickerKeys.roleItem(role.id),
            leadingIcon: const Icon(Symbols.family_restroom),
            onPressed: () => onChanged(RolePhoneContactLabel(role)),
            child: Text(RolePhoneContactLabel(role).text),
          ),
        if (allowsNonRoleLabels)
          MenuItemButton(
            key: PhoneContactLabelPickerKeys.customItem,
            leadingIcon: const Icon(Symbols.edit),
            onPressed: pickCustomName,
            child: Text(texts.labelPicker.customItem),
          ),
      ],
      builder: (_, controller, _) => ActionChip(
        avatar: Icon(switch (label) {
          FreePhoneContactLabel() => Symbols.call,
          RolePhoneContactLabel() => Symbols.family_restroom,
        }),
        tooltip: texts.labelPicker.changeTooltip,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: Text(label.text, overflow: TextOverflow.ellipsis)),
            const Icon(Symbols.arrow_drop_down, size: 18),
          ],
        ),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
      ),
    );
  }
}

abstract final class PhoneContactLabelPickerKeys extends WidgetKeys {
  static const Key plainItem = ValueKey((
    PhoneContactLabelPickerKeys,
    #plainItem,
  ));
  static const Key customItem = ValueKey((
    PhoneContactLabelPickerKeys,
    #customItem,
  ));

  static Key roleItem(String roleId) =>
      ValueKey((PhoneContactLabelPickerKeys, #roleItem, roleId));
}
