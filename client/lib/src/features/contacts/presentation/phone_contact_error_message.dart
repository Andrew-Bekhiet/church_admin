import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact_error.dart';

extension PhoneContactErrorMessage on PhoneContactError {
  String get message => switch (this) {
    PhoneContactError.invalidPhone => t.contacts.error.invalidPhone,
    PhoneContactError.duplicatePhone => t.contacts.error.duplicatePhone,
    PhoneContactError.roleNeedsFamily => t.contacts.error.roleNeedsFamily,
  };
}
