import 'package:church_admin/src/features/contacts/domain/models/phone_contact_label.dart';

extension PhoneContactLabelText on PhoneContactLabel {
  String get text => switch (this) {
    FreePhoneContactLabel(:final text) => text ?? 'رقم الهاتف',
    RolePhoneContactLabel(:final role) => 'رقم الهاتف (${role.name})',
  };
}
