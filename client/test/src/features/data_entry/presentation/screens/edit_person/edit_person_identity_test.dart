import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_identity_section.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_date_field.dart';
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

  tearDown(defaultTearDown);

  group('without the national id feature', () {
    setUp(() {
      harness = EditPersonScreenHarness()..install();
    });

    testWidgets('the national id is not asked for', (tester) async {
      await harness.open(tester, UpdatePerson(person: person));

      expect(
        find.byKey(PersonEditIdentitySectionKeys.nationalIdField),
        findsNothing,
      );
      expect(
        tester.labelIn(find.byKey(PersonEditIdentitySectionKeys.nameField)),
        'الاسم',
      );
    });
  });

  group('with the national id feature', () {
    setUp(() {
      harness = EditPersonScreenHarness()
        ..enablePersonNationalId = true
        ..install();
    });

    testWidgets('the national id is asked for', (tester) async {
      await harness.open(tester, UpdatePerson(person: person));

      expect(
        tester.labelIn(
          find.byKey(PersonEditIdentitySectionKeys.nationalIdField),
        ),
        'الرقم القومي',
      );
    });

    testWidgets('an invalid national id refuses the save', (tester) async {
      await harness.open(tester, UpdatePerson(person: person));

      await tester.enterText(
        find.byKey(PersonEditIdentitySectionKeys.nationalIdField),
        '123',
      );
      await harness.tapSave(tester);

      expect(harness.persons.updatedPeople, isEmpty);
      expect(
        tester.errorIn(
          find.byKey(PersonEditIdentitySectionKeys.nationalIdField),
        ),
        'برجاء إدخال رقم قومي صالح',
      );
    });

    testWidgets('a valid national id is saved', (tester) async {
      await harness.open(tester, UpdatePerson(person: person));

      await tester.enterText(
        find.byKey(PersonEditIdentitySectionKeys.nationalIdField),
        '29901011234567',
      );
      await harness.tapSave(tester);

      expect(harness.persons.updatedPeople.single.nationalId, 29901011234567);
    });
  });

  group('names', () {
    setUp(() {
      harness = EditPersonScreenHarness()..install();
    });

    testWidgets('a blank name refuses the save and asks for it', (
      tester,
    ) async {
      await harness.open(tester, UpdatePerson(person: person));

      await tester.enterText(
        find.byKey(PersonEditIdentitySectionKeys.nameField),
        '  ',
      );
      await harness.tapSave(tester);

      expect(harness.persons.updatedPeople, isEmpty);
      expect(
        tester.errorIn(find.byKey(PersonEditIdentitySectionKeys.nameField)),
        'برجاء إدخال الاسم',
      );
    });

    testWidgets('the birthdate is shown for a person who has one', (
      tester,
    ) async {
      await harness.open(
        tester,
        UpdatePerson(person: person.copyWith(birthdate: DateTime(2000, 5, 17))),
      );

      expect(
        tester.textIn(
          find.descendant(
            of: find.byKey(PersonEditIdentitySectionKeys.birthdateField),
            matching: find.byKey(AdvancedDateFieldKeys.value),
          ),
        ),
        '2000/5/17',
      );
    });
  });
}
