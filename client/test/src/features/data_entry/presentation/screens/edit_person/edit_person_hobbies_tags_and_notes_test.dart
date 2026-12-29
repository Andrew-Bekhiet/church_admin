import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/hobby.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/colored_object_chips.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_hobbies_tags_and_notes_section.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_color_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/multi_object_selection_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const family = Family(id: 'family-id', name: 'أسرة');
  const drawing = Hobby(id: 'drawing', name: 'رسم');
  final person = Person(
    id: 'person-id',
    name: 'مينا',
    family: family,
    familyId: family.id,
  );

  late EditPersonScreenHarness harness;

  Future<void> chooseDrawing(WidgetTester tester) async {
    await harness.scrollTo(
      tester,
      find.byKey(PersonEditHobbiesTagsAndNotesSectionKeys.hobbies),
    );
    await tester.tap(
      find.byKey(PersonEditHobbiesTagsAndNotesSectionKeys.hobbies),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ViewableObjectWidgetKeys.titleFor(drawing.id)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(MultiObjectSelectionDialogKeys.doneButton));
    await tester.pumpAndSettle();
  }

  setUp(() {
    harness = EditPersonScreenHarness();
    harness.hobbies.hobbies = const [drawing];
    harness.install();
  });

  tearDown(defaultTearDown);

  testWidgets('a person without hobbies says so', (tester) async {
    await harness.open(tester, UpdatePerson(person: person));

    expect(
      tester.textIn(
        find.descendant(
          of: find.byKey(PersonEditHobbiesTagsAndNotesSectionKeys.hobbyChips),
          matching: find.byKey(ColoredObjectChipsKeys.empty),
        ),
      ),
      'لا يوجد هوايات',
    );
  });

  testWidgets('chosen hobbies are shown as chips', (tester) async {
    await harness.open(tester, UpdatePerson(person: person));

    await chooseDrawing(tester);

    final name = find.byKey(ColoredObjectChipsKeys.nameFor(drawing.id));
    expect(tester.textIn(name), drawing.name);
    expect(
      find.ancestor(of: name, matching: find.byType(Chip)),
      findsOneWidget,
    );
  });

  testWidgets('chosen hobbies are saved', (tester) async {
    await harness.open(tester, UpdatePerson(person: person));

    await chooseDrawing(tester);
    await harness.tapSave(tester);

    expect(harness.persons.updatedPeople.single.hobbies, [drawing]);
  });

  testWidgets('the notes are saved', (tester) async {
    await harness.open(tester, UpdatePerson(person: person));

    final notes = find.byKey(PersonEditHobbiesTagsAndNotesSectionKeys.notes);
    await harness.scrollTo(tester, notes);
    await tester.enterText(notes, 'يحب الرسم');
    await harness.tapSave(tester);

    expect(harness.persons.updatedPeople.single.notes, 'يحب الرسم');
  });

  testWidgets('clearing the color saves the person without one', (
    tester,
  ) async {
    await harness.open(
      tester,
      UpdatePerson(person: person.copyWith(color: Colors.teal)),
    );

    await harness.scrollTo(
      tester,
      find.byKey(AdvancedColorFieldKeys.clearButton),
    );
    await tester.tap(find.byKey(AdvancedColorFieldKeys.clearButton));
    await tester.pumpAndSettle();
    await harness.tapSave(tester);

    expect(harness.persons.updatedPeople.single.color, isNull);
  });
}
