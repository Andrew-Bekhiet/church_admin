import 'package:church_admin/src/features/contacts/domain/models/phone_contact_error.dart';
import 'package:church_admin/src/features/contacts/presentation/phone_contact_error_message.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_contact_field.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_contacts_editor.dart';
import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const family = Family(id: 'family-id', name: 'أسرة');
  final person = Person(
    id: 'person-id',
    name: 'مينا',
    family: family,
    familyId: family.id,
  );

  late EditPersonScreenHarness harness;

  Future<void> addNumberAndSave(WidgetTester tester, String typed) async {
    await harness.open(tester, UpdatePerson(person: person));
    final add = find.byKey(PhoneContactsEditorKeys.addButton);
    await harness.scrollTo(tester, add);
    await tester.tap(add);
    await tester.pumpAndSettle();
    final contact = tester.widget<PhoneContactField>(
      find.byType(PhoneContactField),
    );
    await tester.enterText(
      find.byKey(PhoneContactFieldKeys.phoneField(contact.contact.key)),
      typed,
    );
    await harness.tapSave(tester);
    await tester.pumpAndSettle();
  }

  setUp(() {
    harness = EditPersonScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('an added number starting with 011 is saved', (tester) async {
    await addNumberAndSave(tester, '01112345678');

    expect(
      harness.persons.updatedPeople.single.contacts.map((c) => c.phone),
      ['+201112345678'],
    );
  });

  group('an added invalid number', () {
    testWidgets('is not saved', (tester) async {
      await addNumberAndSave(tester, '0100');

      expect(harness.persons.updatedPeople, isEmpty);
    });

    testWidgets('says why', (tester) async {
      await addNumberAndSave(tester, '0100');

      final contact = tester.widget<PhoneContactField>(
        find.byType(PhoneContactField),
      );
      expect(
        tester.errorIn(
          find.byKey(PhoneContactFieldKeys.phoneField(contact.contact.key)),
        ),
        PhoneContactError.invalidPhone.message,
      );
    });
  });
}
