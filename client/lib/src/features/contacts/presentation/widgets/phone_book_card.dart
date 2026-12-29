import 'package:church_admin/src/core/domain/entity/viewable_with_id.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_number_property_widget.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class PhoneBookCard extends ConsumerWidget {
  final List<PhoneContact> own;
  final List<FamilyPhoneContact> family;
  final ViewableWithID owner;
  final void Function(String phone, {required bool isFamilyNumber}) onCall;
  final void Function(String phone)? onAddToContacts;

  const PhoneBookCard({
    required this.owner,
    required this.onCall,
    this.own = const [],
    this.family = const [],
    this.onAddToContacts,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final phones = ref.read(phoneNumberServiceProvider);

    return Card.filled(
      key: PhoneBookCardKeys.card,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: theme.colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              leading: Icon(
                Symbols.contact_phone,
                color: theme.colorScheme.primary,
              ),
              title: Text('أرقام التواصل', style: theme.textTheme.titleMedium),
            ),
            if (own.isEmpty && family.isEmpty)
              const ListTile(
                key: PhoneBookCardKeys.empty,
                leading: Icon(Symbols.warning),
                title: Text('لا توجد أرقام هاتف'),
              ),
            for (final contact in own)
              PhoneNumberPropertyWidget(
                key: PhoneBookCardKeys.contact(contact.id),
                [
                  contact.label ?? 'رقم الهاتف',
                  if (contact.isMainPhone) '(أساسي)',
                ].join(' '),
                phones.toDisplay(contact.phone),
                (phone) => onCall(phone, isFamilyNumber: false),
                owner: owner,
                isFamilyNumber: false,
                addToContacts: onAddToContacts,
              ),
            if (own.isNotEmpty && family.isNotEmpty) const Divider(),
            if (family.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, top: 8),
                child: Text(
                  'أرقام الأسرة',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            for (final relative in family)
              PhoneNumberPropertyWidget(
                key: PhoneBookCardKeys.contact(relative.contact.id),
                relative.roleLabel,
                phones.toDisplay(relative.contact.phone),
                (phone) => onCall(phone, isFamilyNumber: true),
                owner: owner,
                isFamilyNumber: true,
                addToContacts: onAddToContacts,
              ),
          ],
        ),
      ),
    );
  }
}

abstract final class PhoneBookCardKeys extends WidgetKeys {
  static const Key card = ValueKey((PhoneBookCardKeys, #card));
  static const Key empty = ValueKey((PhoneBookCardKeys, #empty));

  static Key contact(String contactId) =>
      ValueKey((PhoneBookCardKeys, #contact, contactId));
}
