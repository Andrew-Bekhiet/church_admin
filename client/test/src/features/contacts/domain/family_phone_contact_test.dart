import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const familyId = 'the-family';
  const fatherNumber = FamilyPhoneContact(
    contact: PhoneContact(id: 'father-number', phone: '+201003333333'),
    role: PersonType(id: 'father', name: 'الأب', isFamilyAdmin: true),
  );

  test('a number inserted along with its new family leaves the family to the '
      'parent insert', () {
    expect(fatherNumber.toInsertInput().toJson(), isNot(contains('familyId')));
  });

  test('a number added to an existing family names that family', () {
    final familyUuid = familyId.toUuid();

    expect(
      fatherNumber.toInsertInput(familyId: familyId).toJson(),
      containsPair('familyId', familyUuid.toString()),
    );
  });
}
