import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fatherType = PersonType(id: 'father', name: 'الاب');

  const mainPhone = PhoneContact(
    id: 'c1',
    phone: '01000000001',
    isMainPhone: true,
  );
  const otherPhone = PhoneContact(id: 'c2', phone: '01000000002');
  const anotherPhone = PhoneContact(id: 'c4', phone: '01000000004');
  const familyPhone = PhoneContact(id: 'c3', phone: '01000000003');

  Person personWith({
    List<PhoneContact> contacts = const [],
    List<FamilyPhoneContact> familyContacts = const [],
  }) => Person(
    id: 'p1',
    name: 'مينا',
    contacts: contacts,
    familyContacts: familyContacts,
  );

  test('without a main phone the first own phone is chosen', () {
    final recipient = Recipient.of(
      personWith(contacts: [otherPhone, anotherPhone]),
    );

    expect(recipient.selectedPhone, otherPhone);
  });

  test('a person without own phones falls back to a family phone', () {
    final recipient = Recipient.of(
      personWith(
        familyContacts: [
          const FamilyPhoneContact(contact: familyPhone, role: fatherType),
        ],
      ),
    );

    expect(recipient.selectedPhone, familyPhone);
  });

  test('the main phone comes first and is chosen, before family phones', () {
    final recipient = Recipient.of(
      personWith(
        contacts: [otherPhone, mainPhone],
        familyContacts: [
          const FamilyPhoneContact(contact: familyPhone, role: fatherType),
        ],
      ),
    );

    expect(recipient.phones, [mainPhone, otherPhone, familyPhone]);
    expect(recipient.selectedPhone, mainPhone);
  });

  test('a family phone that is the same number is offered once', () {
    final recipient = Recipient.of(
      personWith(
        contacts: [mainPhone],
        familyContacts: [
          FamilyPhoneContact(
            contact: PhoneContact(id: 'c9', phone: mainPhone.phone),
            role: fatherType,
          ),
        ],
      ),
    );

    expect(recipient.phones, [mainPhone]);
  });

  test('a person with no phone at all has none chosen', () {
    final recipient = Recipient.of(personWith());

    expect(recipient.selectedPhone, isNull);
  });

  test('only the person’s own numbers count as theirs', () {
    final recipient = Recipient.of(
      personWith(
        contacts: [mainPhone],
        familyContacts: [
          const FamilyPhoneContact(contact: familyPhone, role: fatherType),
        ],
      ),
    );

    expect(recipient.ownContacts, [mainPhone]);
  });

  test('a family number is labelled with the relative’s role', () {
    const labelledFamilyPhone = PhoneContact(
      id: 'c5',
      phone: '01000000005',
      label: 'شغل',
    );
    final recipient = Recipient.of(
      personWith(
        familyContacts: [
          const FamilyPhoneContact(
            contact: labelledFamilyPhone,
            role: fatherType,
          ),
        ],
      ),
    );

    expect(
      recipient.selectedPhoneLabel,
      '${fatherType.name} · ${labelledFamilyPhone.label}',
    );
  });

  test('an unlabelled family number is labelled with the role alone', () {
    final recipient = Recipient.of(
      personWith(
        familyContacts: [
          const FamilyPhoneContact(contact: familyPhone, role: fatherType),
        ],
      ),
    );

    expect(recipient.selectedPhoneLabel, fatherType.name);
  });

  test('a number shared with the family keeps the person’s own label', () {
    const labelledPhone = PhoneContact(
      id: 'c5',
      phone: '01000000005',
      label: 'شغل',
    );
    final recipient = Recipient.of(
      personWith(
        contacts: [labelledPhone],
        familyContacts: [
          FamilyPhoneContact(
            contact: PhoneContact(id: 'c9', phone: labelledPhone.phone),
            role: fatherType,
          ),
        ],
      ),
    );

    expect(recipient.selectedPhoneLabel, labelledPhone.label);
  });
}
