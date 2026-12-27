import 'package:church_admin/src/core/utils/arabic_digits_in_text.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/contacts/domain/models/family_phone_contact.dart';
import 'package:church_admin/src/features/contacts/domain/models/phone_contact.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request_field.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_edit_request_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_edit_requests_list.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_requests_fixtures.dart';

void main() {
  group('ServantEditRequestsList', () {
    const secondClass = ServantRequestsFixtures.secondClass;
    const firstEdit = ServantRequestsFixtures.firstEdit;

    Future<void> pumpList(
      WidgetTester tester,
      List<CohortRequest<EditRequest>> requests, {
      Map<String, ResolvedPersonInfo> directory = const {},
    }) => SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ServantEditRequestsList(
          requests: requests,
          directory: directory,
          isSubmitting: false,
          onApprove: (_) {},
          onReject: (_) {},
        ),
      ),
    );

    testWidgets('no edit request shows the empty state', (tester) async {
      await pumpList(tester, const []);

      expect(find.byKey(ServantEditRequestsListKeys.empty), findsOneWidget);
    });

    testWidgets('each request shows the class it waits in', (tester) async {
      await pumpList(tester, const [
        CohortRequest(cohort: secondClass, request: firstEdit),
      ]);

      expect(
        tester
            .widget<Text>(
              find.byKey(ServantEditRequestCardKeys.classNameFor(firstEdit.id)),
            )
            .data,
        secondClass.name,
      );
    });

    testWidgets('a phone edit shows the number Church Admin holds as the '
        "current one, as the Core keeps none of Church Admin's numbers", (
      tester,
    ) async {
      const heldPhone = '01211111111';
      final record = ResolvedPersonInfo(
        personRef: firstEdit.personRef,
        displayName: firstEdit.displayName,
        phone: heldPhone,
      );
      await pumpList(
        tester,
        const [CohortRequest(cohort: secondClass, request: firstEdit)],
        directory: {firstEdit.personRef: record},
      );

      final current = tester.widget<Text>(
        find.byKey(
          ServantEditRequestCardKeys.currentFor(
            firstEdit.id,
            EditRequestField.phone,
          ),
        ),
      );
      expect(current.data, contains(heldPhone.leftToRightWithArabicDigits));
      expect(current.data, contains(EditRequestField.phone.label));
    });

    group("a father phone edit's current line", () {
      const fatherPhoneEdit = EditRequest(
        id: 'edit-father',
        personRef: 'person-1',
        displayName: 'كيرلس بولس',
        state: 'pending',
        changes: {EditRequestField.fatherPhone: '+201200000000'},
        current: {EditRequestField.fatherPhone: null},
      );
      const father = PersonType(id: 'father', name: 'الأب');
      const heldPhone = '+201011112222';

      /// The current line of [fatherPhoneEdit], Church Admin holding
      /// [heldPhone] as the father's number.
      Future<String> pumpCurrentLine(WidgetTester tester) async {
        await pumpList(
          tester,
          const [CohortRequest(cohort: secondClass, request: fatherPhoneEdit)],
          directory: {
            fatherPhoneEdit.personRef: ResolvedPersonInfo.fromPerson(
              Person(
                id: fatherPhoneEdit.personRef,
                name: fatherPhoneEdit.displayName,
                familyContacts: const [
                  FamilyPhoneContact(
                    contact: PhoneContact(id: 'father-phone', phone: heldPhone),
                    role: father,
                  ),
                ],
              ),
            ),
          },
        );

        return tester
                .widget<Text>(
                  find.byKey(
                    ServantEditRequestCardKeys.currentFor(
                      fatherPhoneEdit.id,
                      EditRequestField.fatherPhone,
                    ),
                  ),
                )
                .data ??
            '';
      }

      testWidgets('sets only the number apart left to right, after whose '
          'number it is', (tester) async {
        expect(
          await pumpCurrentLine(tester),
          contains('${father.name}: ${heldPhone.leftToRightWithArabicDigits}'),
        );
      });

      testWidgets('reads whose number it is right to left on the right, and '
          'the number left to right on the left, its «+» first', (
        tester,
      ) async {
        final line = await pumpCurrentLine(tester);
        final painter = TextPainter(
          text: TextSpan(text: line),
          textDirection: TextDirection.rtl,
        )..layout();
        addTearDown(painter.dispose);
        final roleStart = line.indexOf('${father.name}: ');
        final phoneStart = line.indexOf('+');
        final phone = heldPhone.withArabicDigits;
        List<TextBox> boxesOf(int start, int length) =>
            painter.getBoxesForSelection(
              TextSelection(baseOffset: start, extentOffset: start + length),
            );

        expect(
          [
            for (int i = father.name.length - 1; i >= 0; i--)
              boxesOf(roleStart + i, 1).map((box) => box.left).min,
          ],
          isSorted<num>(),
          reason: 'its letters, last to first, run left to right',
        );
        expect(
          boxesOf(roleStart, father.name.length).map((box) => box.left).min,
          greaterThanOrEqualTo(
            boxesOf(phoneStart, phone.length).map((box) => box.right).max,
          ),
          reason: 'whose number it is sits right of the number',
        );
        expect(
          [
            for (int i = 0; i < phone.length; i++)
              boxesOf(phoneStart + i, 1).map((box) => box.left).min,
          ],
          isSorted<num>(),
          reason: 'the number runs left to right as written, its «+» first',
        );
      });
    });
  });
}
