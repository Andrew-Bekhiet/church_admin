import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_pastoral_dates_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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

  Future<void> confirm(WidgetTester tester, Type pickerDialog) async {
    await tester.tap(
      find
          .descendant(
            of: find.byType(pickerDialog),
            matching: find.byType(TextButton),
          )
          .last,
    );
    await tester.pumpAndSettle();
  }

  Future<void> pickDate(WidgetTester tester, Key field) async {
    await harness.scrollTo(tester, find.byKey(field));
    await tester.tap(find.byKey(field));
    await tester.pumpAndSettle();
    await confirm(tester, DatePickerDialog);
  }

  setUp(() {
    harness = EditPersonScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('the last communion is picked as a date only', (tester) async {
    await harness.open(tester, UpdatePerson(person: person));

    await pickDate(tester, PersonEditPastoralDatesSectionKeys.lastKodas);

    expect(find.byType(TimePickerDialog), findsNothing);
  });

  testWidgets('the last visit is picked as a date and a time', (tester) async {
    await harness.open(tester, UpdatePerson(person: person));

    await pickDate(tester, PersonEditPastoralDatesSectionKeys.lastVisit);

    expect(find.byType(TimePickerDialog), findsOneWidget);
  });

  testWidgets('a picked last communion is saved as recorded by the user', (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: person));

    await pickDate(tester, PersonEditPastoralDatesSectionKeys.lastKodas);
    await harness.tapSave(tester);

    expect(
      harness.persons.updatedPeople.single.lastKodas?.recordedBy,
      EditPersonScreenHarness.userWhoWritesEverything.uid,
    );
  });

  testWidgets('a picked last visit is saved once its time is confirmed', (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: person));

    await pickDate(tester, PersonEditPastoralDatesSectionKeys.lastVisit);
    await confirm(tester, TimePickerDialog);
    await harness.tapSave(tester);

    expect(harness.persons.updatedPeople.single.lastVisit, isNotNull);
  });

  testWidgets('a person with no recorded dates is saved without any', (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: person));

    await harness.tapSave(tester);

    expect(harness.persons.updatedPeople.single.lastCall, isNull);
  });
}
