import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a new number leaves its id to the database', () {
    const draftNumber = PhoneContact(
      id: '00000000-0000-4000-8000-00000000c001',
      phone: '+201003333333',
    );

    final insert = draftNumber.toInsertInput().toJson();

    expect(insert, isNot(contains('id')));
    expect(insert, containsPair('phone', '+201003333333'));
  });
}
