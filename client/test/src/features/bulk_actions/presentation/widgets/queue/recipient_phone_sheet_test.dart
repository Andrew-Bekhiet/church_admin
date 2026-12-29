import 'package:church_admin/src/features/bulk_actions/domain/models/recipient.dart';
import 'package:church_admin/src/features/bulk_actions/presentation/widgets/queue/recipient_phone_sheet.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../material_ui_test_app.dart';

void main() {
  const openSheetKey = ValueKey(#openSheet);
  const pickedKey = ValueKey(#picked);
  const fatherType = PersonType(id: 'father', name: 'الأب');
  const ownPhone = PhoneContact(id: 'c1', phone: '01000000001');
  const familyPhone = PhoneContact(id: 'c2', phone: '01000000002');

  Future<void> openSheetFor(WidgetTester tester, Recipient recipient) async {
    PhoneContact? picked;
    await tester.pumpWidget(
      MaterialUiTestApp.withThemeAndLocale(
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              TextButton(
                key: openSheetKey,
                onPressed: () async {
                  final phone = await RecipientPhoneSheet.show(
                    context,
                    recipient: recipient,
                  );
                  setState(() => picked = phone);
                },
                child: const Text('open'),
              ),
              Text(picked?.phone ?? '', key: pickedKey),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(openSheetKey));
    await tester.pumpAndSettle();
  }

  testWidgets('picking a number hands it back from the sheet', (tester) async {
    await openSheetFor(
      tester,
      Recipient.of(
        Person(
          id: 'p1',
          name: 'مينا',
          contacts: const [ownPhone],
          familyContacts: const [
            FamilyPhoneContact(contact: familyPhone, role: fatherType),
          ],
        ),
      ),
    );

    await tester.tap(
      find.byKey(RecipientPhoneSheetKeys.optionFor(familyPhone)),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(find.byKey(pickedKey)).data, familyPhone.phone);
  });

  testWidgets('family numbers are listed under their own heading after the '
      'person’s own', (tester) async {
    await openSheetFor(
      tester,
      Recipient.of(
        Person(
          id: 'p1',
          name: 'مينا',
          contacts: const [ownPhone],
          familyContacts: const [
            FamilyPhoneContact(contact: familyPhone, role: fatherType),
          ],
        ),
      ),
    );

    final tops = [
      RecipientPhoneSheetKeys.ownHeading,
      RecipientPhoneSheetKeys.optionFor(ownPhone),
      RecipientPhoneSheetKeys.familyHeading,
      RecipientPhoneSheetKeys.optionFor(familyPhone),
    ].map((key) => tester.getTopLeft(find.byKey(key)).dy).toList();

    expect(tops, [...tops]..sort());
  });
}
