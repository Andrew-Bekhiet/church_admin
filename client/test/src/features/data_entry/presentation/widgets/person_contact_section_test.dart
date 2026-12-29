import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_book_card.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person_contact_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../material_ui_test_app.dart';
import '../../../../utils.dart';

void main() {
  const motherNumber = FamilyPhoneContact(
    contact: PhoneContact(id: 'mother-number', phone: '+201003333333'),
    role: PersonType(id: 'mother', name: 'الأم', isFamilyAdmin: true),
    personId: 'the-mother',
  );

  tearDown(defaultTearDown);

  testWidgets("a family admin's info hides the family numbers", (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Scaffold(
          body: SingleChildScrollView(
            child: PersonContactSection(
              person: Person(
                id: 'the-father',
                name: 'الأب',
                personType: const PersonType(
                  id: 'father',
                  name: 'الأب',
                  isFamilyAdmin: true,
                ),
                familyContacts: const [motherNumber],
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      find.byKey(PhoneBookCardKeys.contact(motherNumber.contact.id)),
      findsNothing,
    );
  });

  testWidgets("a child's info shows the family admins' numbers", (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: Scaffold(
          body: SingleChildScrollView(
            child: PersonContactSection(
              person: Person(
                id: 'the-child',
                name: 'الابن',
                personType: const PersonType(id: 'son', name: 'ابن'),
                familyContacts: const [motherNumber],
              ),
            ),
          ),
        ),
      ),
    );

    expect(
      find.byKey(PhoneBookCardKeys.contact(motherNumber.contact.id)),
      findsOneWidget,
    );
  });
}
