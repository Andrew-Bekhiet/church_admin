import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/contacts/presentation/widgets/phone_book_card.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/phone_number_property_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../material_ui_test_app.dart';
import '../../../shown_texts.dart';
import '../../../utils.dart';

void main() {
  const father = PersonType(id: 'father', name: 'الأب', isFamilyAdmin: true);

  const ownMain = PhoneContact(
    id: 'own-main',
    phone: '+201001111111',
    isMainPhone: true,
  );
  const ownWork = PhoneContact(
    id: 'own-work',
    phone: '+201002222222',
    label: 'عمل',
  );
  const fatherNumber = FamilyPhoneContact(
    contact: PhoneContact(id: 'father-number', phone: '+201003333333'),
    role: father,
    personId: 'the-father',
  );

  tearDown(defaultTearDown);

  Finder labelOf(Key contact) => find.descendant(
    of: find.byKey(contact),
    matching: find.byKey(PhoneNumberPropertyWidgetKeys.title),
  );

  Finder valueOf(Key contact) => find.descendant(
    of: find.byKey(contact),
    matching: find.byKey(PhoneNumberPropertyWidgetKeys.value),
  );

  Future<void> pumpCard(
    WidgetTester tester, {
    List<PhoneContact> own = const [],
    List<FamilyPhoneContact> family = const [],
  }) => tester.pumpWidget(
    MaterialUiTestApp.withThemeAndLocale(
      child: Scaffold(
        body: SingleChildScrollView(
          child: PhoneBookCard(
            owner: Person(id: 'owner', name: 'مالك'),
            own: own,
            family: family,
            onCall: (_, {required isFamilyNumber}) {},
          ),
        ),
      ),
    ),
  );

  testWidgets('the main number is marked as main', (tester) async {
    await pumpCard(tester, own: [ownMain, ownWork]);

    expect(
      tester.textIn(labelOf(PhoneBookCardKeys.contact(ownMain.id))),
      'رقم الهاتف (أساسي)',
    );
  });

  testWidgets('numbers are shown in local format', (tester) async {
    await pumpCard(tester, own: [ownWork]);

    expect(
      tester.textIn(valueOf(PhoneBookCardKeys.contact(ownWork.id))),
      '01002222222',
    );
  });

  testWidgets("family numbers are labelled by the relative's role", (
    tester,
  ) async {
    await pumpCard(tester, own: [ownMain], family: [fatherNumber]);

    expect(
      tester.textIn(
        labelOf(PhoneBookCardKeys.contact(fatherNumber.contact.id)),
      ),
      fatherNumber.roleLabel,
    );
  });

  testWidgets('having no numbers at all is called out', (tester) async {
    await pumpCard(tester);

    expect(find.byKey(PhoneBookCardKeys.empty), findsOneWidget);
  });
}
