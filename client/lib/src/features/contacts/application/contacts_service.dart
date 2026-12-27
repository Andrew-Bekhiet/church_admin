import 'package:flutter_contacts/flutter_contacts.dart';

export 'package:flutter_contacts/flutter_contacts.dart'
    show Contact, Name, Phone;

class ContactsService {
  const ContactsService();

  Future<Contact?> pickContact() async {
    return FlutterContacts.native.showPicker(
      properties: {ContactProperty.name, ContactProperty.phone},
    );
  }

  Future<void> insertContact(Contact contact) async {
    await FlutterContacts.create(contact);
  }
}
