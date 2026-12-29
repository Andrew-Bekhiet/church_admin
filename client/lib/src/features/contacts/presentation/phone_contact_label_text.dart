import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_label.dart';

extension PhoneContactLabelText on PhoneContactLabel {
  String get text => switch (this) {
    FreePhoneContactLabel(:final text) =>
      text ?? t.contacts.labelText.defaultLabel,
    RolePhoneContactLabel(:final role) => t.contacts.labelText.roleLabel(
      role: role.name,
    ),
  };
}
