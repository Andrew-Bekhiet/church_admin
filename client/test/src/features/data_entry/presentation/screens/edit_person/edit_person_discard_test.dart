import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/screens/edit_person/edit_person_save_button.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_identity_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const renamed = 'مينا جرجس';
  final person = Person(id: 'person-id', name: 'مينا');

  late EditPersonScreenHarness harness;

  Future<void> renameAndPressBack(WidgetTester tester) async {
    await harness.open(tester, UpdatePerson(person: person));
    await tester.enterText(
      find.byKey(PersonEditIdentitySectionKeys.nameField),
      renamed,
    );
    await harness.pressBack(tester);
  }

  setUp(() {
    harness = EditPersonScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('leaving after changing the name asks to discard', (
    tester,
  ) async {
    await renameAndPressBack(tester);

    harness.expectDiscardDialogShown(tester);
  });

  testWidgets('choosing to stay keeps the screen and the edit', (tester) async {
    await renameAndPressBack(tester);

    await tester.tap(find.byKey(ConfirmationDialogKeys.cancelButton));
    await tester.pumpAndSettle();

    expect(
      tester.inputIn(find.byKey(PersonEditIdentitySectionKeys.nameField)),
      renamed,
    );
  });

  testWidgets('choosing to discard leaves the screen', (tester) async {
    await renameAndPressBack(tester);

    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();

    expect(find.byKey(EditPersonSaveButtonKeys.saveButton), findsNothing);
    expect(find.byKey(EditPersonScreenHarnessKeys.openButton), findsOneWidget);
  });

  testWidgets('leaving after typing the name back does not ask', (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: person));
    final name = find.byKey(PersonEditIdentitySectionKeys.nameField);
    await tester.enterText(name, renamed);
    await tester.enterText(name, 'مينا');

    await harness.pressBack(tester);

    expect(find.byKey(ConfirmationDialogKeys.title), findsNothing);
    expect(find.byKey(EditPersonScreenHarnessKeys.openButton), findsOneWidget);
  });

  testWidgets('without edits the back gesture previews the page below', (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: person));

    expect(
      ModalRoute.of(
        tester.element(find.byKey(EditPersonSaveButtonKeys.saveButton)),
      )?.popDisposition,
      RoutePopDisposition.pop,
    );
  });

  testWidgets(
    'after changing the name the back gesture waits for the discard question',
    (
      tester,
    ) async {
      await harness.open(tester, UpdatePerson(person: person));

      await tester.enterText(
        find.byKey(PersonEditIdentitySectionKeys.nameField),
        renamed,
      );
      await tester.pump();

      expect(
        ModalRoute.of(
          tester.element(find.byKey(EditPersonSaveButtonKeys.saveButton)),
        )?.popDisposition,
        RoutePopDisposition.doNotPop,
      );
    },
  );
}
