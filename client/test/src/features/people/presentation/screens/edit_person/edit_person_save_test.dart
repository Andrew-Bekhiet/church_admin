import 'dart:async';

import 'package:church_admin/src/core/widgets/ca_error_dialog.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_save_button.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_save_progress_message.dart';
import 'package:church_admin/src/features/people/presentation/screens/edit_person/edit_person_screen.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_identity_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  Finder nameField() => find.byKey(PersonEditIdentitySectionKeys.nameField);

  Future<void> createNamedPersonInFamily(WidgetTester tester) async {
    await harness.open(tester, const CreatePersonInFamily(family: family));
    await tester.enterText(nameField(), 'جرجس');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();
  }

  setUp(() {
    harness = EditPersonScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('saving a new person creates it with the entered name', (
    tester,
  ) async {
    await createNamedPersonInFamily(tester);

    expect(harness.persons.createdPeople.single.name, 'جرجس');
  });

  testWidgets('saving a new person opens its details', (tester) async {
    await createNamedPersonInFamily(tester);

    expect(
      tester.textIn(find.byKey(EditPersonScreenHarnessKeys.viewedPerson)),
      'viewing ${harness.persons.createdPeople.single.id}',
    );
  });

  testWidgets('saving an existing person goes back to the previous screen', (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: person));

    await tester.enterText(nameField(), 'مينا جرجس');
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(harness.persons.updatedPeople.single.name, 'مينا جرجس');
    expect(find.byKey(EditPersonScreenHarnessKeys.openButton), findsOneWidget);
  });

  testWidgets('a successful save announces it', (tester) async {
    await harness.open(tester, UpdatePerson(person: person));

    await tester.enterText(nameField(), 'مينا جرجس');
    await harness.tapSave(tester);

    expect(
      tester.textIn(find.byKey(EditPersonScreenKeys.savedMessage)),
      'تم بنجاح',
    );
  });

  testWidgets('while saving the message says so and the button is disabled', (
    tester,
  ) async {
    final gate = harness.persons.saveGate = Completer<void>();
    await harness.open(tester, UpdatePerson(person: person));

    await harness.tapSave(tester);

    expect(
      tester.textIn(find.byKey(EditPersonSaveProgressMessageKeys.message)),
      'جار الحفظ ...',
    );
    expect(
      tester
          .widget<FloatingActionButton>(
            find.byKey(EditPersonSaveButtonKeys.saveButton),
          )
          .onPressed,
      isNull,
    );

    gate.complete();
    await tester.pumpAndSettle();
  });

  testWidgets(
    'the saving message goes once saved, even behind an earlier message',
    (tester) async {
      final gate = harness.persons.saveGate = Completer<void>();
      await harness.open(tester, UpdatePerson(person: person));
      ScaffoldMessenger.of(
        tester.element(find.byType(EditPersonScreen)),
      ).showSnackBar(
        const SnackBar(
          content: Text(
            'رسالة سابقة',
            key: EditPersonScreenHarnessKeys.earlierMessage,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.byKey(EditPersonSaveButtonKeys.saveButton));
      await tester.pump(const Duration(milliseconds: 50));

      expect(
        tester.textIn(find.byKey(EditPersonSaveProgressMessageKeys.message)),
        'جار الحفظ ...',
      );
      expect(
        find.byKey(EditPersonScreenHarnessKeys.earlierMessage),
        findsNothing,
      );

      gate.complete();
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pumpAndSettle();

      expect(
        find.byKey(EditPersonSaveProgressMessageKeys.message),
        findsNothing,
      );
    },
  );

  testWidgets('a failed save shows the error and keeps the screen', (
    tester,
  ) async {
    harness.persons.saveError = Exception('connection lost');
    await harness.open(tester, UpdatePerson(person: person));

    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(find.byType(CAErrorDialog), findsOneWidget);
    expect(find.byKey(EditPersonSaveButtonKeys.saveButton), findsOneWidget);
  });

  testWidgets('a failed save is reported with the names of the fields that '
      'changed, without their values', (tester) async {
    harness.persons.saveError = Exception('connection lost');
    await harness.open(tester, UpdatePerson(person: person));

    await tester.enterText(
      find.byKey(PersonEditIdentitySectionKeys.nameField),
      'اسم جديد',
    );
    await harness.tapSave(tester);
    await tester.pumpAndSettle();

    expect(
      harness.logging.reportedErrors.single.data,
      {
        'objectType': 'Person',
        'objectId': person.id,
        'changedFields': ['name'],
      },
    );
  });
}
