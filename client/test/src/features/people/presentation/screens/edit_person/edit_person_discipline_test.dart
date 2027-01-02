import 'dart:async';

import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/object_selection_dialog.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/viewable_object_widget.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:church_admin/src/features/people/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/people/presentation/widgets/person/person_edit_work_section.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../shown_texts.dart';
import '../../../../../utils.dart';
import 'edit_person_screen_harness.dart';

void main() {
  const family = Family(id: 'family-id', name: 'أسرة');
  final employed = Person(
    id: 'person-id',
    name: 'مينا',
    family: family,
    familyId: family.id,
  );

  const bachelor = Qualification(id: 'bachelor', name: 'بكالوريوس');
  const engineering = College(id: 'engineering', name: 'هندسة');

  late EditPersonScreenHarness harness;

  setUp(() {
    harness = EditPersonScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  Future<void> createDiscipline(WidgetTester tester, String name) async {
    await harness.openPicker(
      tester,
      find.byKey(PersonEditWorkSectionKeys.discipline),
    );
    await tester.enterText(
      find.descendant(
        of: find.byType(ObjectSelectionDialog<Discipline>),
        matching: find.byType(TextField),
      ),
      name,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(ObjectSelectionDialogKeys.addCustomButton));
    await tester.pumpAndSettle();
  }

  testWidgets('the discipline picker offers only the disciplines linked to the '
      "person's qualification", (tester) async {
    const accounting = Discipline(
      id: 'accounting',
      name: 'محاسبة',
      qualification: bachelor,
    );
    const nursing = Discipline(
      id: 'nursing',
      name: 'تمريض',
      qualification: Qualification(id: 'diploma', name: 'دبلوم'),
    );
    harness = EditPersonScreenHarness(disciplines: [accounting, nursing])
      ..install();
    await harness.open(
      tester,
      UpdatePerson(person: employed.copyWith(qualification: bachelor)),
    );

    await harness.openPicker(
      tester,
      find.byKey(PersonEditWorkSectionKeys.discipline),
    );

    expect(harness.optionFor(accounting), findsOneWidget);
    expect(harness.optionFor(nursing), findsNothing);
  });

  testWidgets('the discipline picker tells two disciplines of one name apart '
      'when they share the qualification and only one names a college', (
    tester,
  ) async {
    const ofBachelor = Discipline(
      id: 'of-bachelor',
      name: 'محاسبة',
      qualification: bachelor,
    );
    const ofBachelorOfEngineering = Discipline(
      id: 'of-bachelor-of-engineering',
      name: 'محاسبة',
      qualification: bachelor,
      college: engineering,
    );
    harness = EditPersonScreenHarness(
      disciplines: [ofBachelor, ofBachelorOfEngineering],
    )..install();
    await harness.open(
      tester,
      UpdatePerson(person: employed.copyWith(qualification: bachelor)),
    );

    await harness.openPicker(
      tester,
      find.byKey(PersonEditWorkSectionKeys.discipline),
    );

    expect(
      tester.textIn(
        find.byKey(ViewableObjectWidgetKeys.secondLineFor(ofBachelor.id)),
      ),
      bachelor.name,
    );
    expect(
      tester.textIn(
        find.byKey(
          ViewableObjectWidgetKeys.secondLineFor(ofBachelorOfEngineering.id),
        ),
      ),
      '${bachelor.name}، ${engineering.name}',
    );
  });

  testWidgets('a discipline added for a graduate who still holds a college is '
      'linked to the qualification only', (tester) async {
    await harness.open(
      tester,
      UpdatePerson(
        person: employed.copyWith(
          qualification: bachelor,
          college: engineering,
        ),
      ),
    );

    await createDiscipline(tester, 'محاسبة');

    final added = harness.disciplines.createdObjects.single;
    expect((added.qualification, added.college), (bachelor, null));
  });

  testWidgets('a university student who chooses a college is asked for the '
      'discipline', (tester) async {
    final student = employed.copyWith(
      workStatus: WorkStatus.student,
      studyYear: StudyYear(order: 13, name: 'أولى جامعة'),
    );
    harness = EditPersonScreenHarness(colleges: [engineering])..install();
    await harness.open(tester, UpdatePerson(person: student));
    final disciplineField = find.byKey(PersonEditWorkSectionKeys.discipline);
    expect(disciplineField, findsNothing);

    await harness.chooseFrom(
      tester,
      find.byKey(PersonEditWorkSectionKeys.college),
      engineering,
    );

    expect(disciplineField, findsOneWidget);
  });

  testWidgets('a discipline linked only to the replaced college is not saved', (
    tester,
  ) async {
    const commerce = College(id: 'commerce', name: 'تجارة');
    final student = employed.copyWith(
      workStatus: WorkStatus.student,
      studyYear: StudyYear(order: 13, name: 'أولى جامعة'),
      college: engineering,
      discipline: const Discipline(
        id: 'civil',
        name: 'هندسة مدنية',
        college: engineering,
      ),
    );
    harness = EditPersonScreenHarness(colleges: [commerce])..install();
    await harness.open(tester, UpdatePerson(person: student));

    await harness.chooseFrom(
      tester,
      find.byKey(PersonEditWorkSectionKeys.college),
      commerce,
    );
    await harness.tapSave(tester);

    final saved = harness.persons.updatedPeople.single;
    expect((saved.college, saved.discipline), (commerce, null));
  });

  testWidgets('a discipline whose creation finishes is chosen for the person', (
    tester,
  ) async {
    await harness.open(
      tester,
      UpdatePerson(person: employed.copyWith(qualification: bachelor)),
    );

    await createDiscipline(tester, 'محاسبة');
    await harness.tapSave(tester);

    final saved = harness.persons.updatedPeople.single;
    expect(saved.discipline, harness.disciplines.createdObjects.single);
  });

  testWidgets('a discipline whose creation finishes after its qualification '
      'was replaced is not chosen', (tester) async {
    const diploma = Qualification(id: 'diploma', name: 'دبلوم');
    harness = EditPersonScreenHarness(qualifications: [diploma])..install();
    final creation = Completer<void>();
    harness.disciplines.saveGate = creation;
    await harness.open(
      tester,
      UpdatePerson(person: employed.copyWith(qualification: bachelor)),
    );
    await createDiscipline(tester, 'محاسبة');
    await harness.chooseFrom(
      tester,
      find.byKey(PersonEditWorkSectionKeys.qualification),
      diploma,
    );

    creation.complete();
    await tester.pumpAndSettle();
    await harness.tapSave(tester);

    expect(harness.disciplines.createdObjects, hasLength(1));
    final saved = harness.persons.updatedPeople.single;
    expect((saved.qualification, saved.discipline), (diploma, null));
  });

  testWidgets('a discipline whose creation finishes after its qualification '
      'was removed does not replace the one recorded', (tester) async {
    const law = Discipline(id: 'law', name: 'حقوق', qualification: bachelor);
    final creation = Completer<void>();
    harness.disciplines.saveGate = creation;
    await harness.open(
      tester,
      UpdatePerson(
        person: employed.copyWith(qualification: bachelor, discipline: law),
      ),
    );
    await createDiscipline(tester, 'محاسبة');
    await tester.tap(
      find.descendant(
        of: find.byKey(PersonEditWorkSectionKeys.qualification),
        matching: find.byKey(
          AdvancedSingleObjectSelectionFieldKeys.clearButton,
        ),
      ),
    );
    await tester.pumpAndSettle();

    creation.complete();
    await tester.pumpAndSettle();
    await harness.tapSave(tester);

    expect(harness.disciplines.createdObjects, hasLength(1));
    final saved = harness.persons.updatedPeople.single;
    expect((saved.qualification, saved.discipline), (null, law));
  });

  testWidgets('a discipline whose creation finishes does not replace the one '
      'chosen meanwhile', (tester) async {
    const law = Discipline(id: 'law', name: 'حقوق', qualification: bachelor);
    harness = EditPersonScreenHarness(disciplines: [law])..install();
    final creation = Completer<void>();
    harness.disciplines.saveGate = creation;
    await harness.open(
      tester,
      UpdatePerson(person: employed.copyWith(qualification: bachelor)),
    );
    await createDiscipline(tester, 'محاسبة');
    await harness.chooseFrom(
      tester,
      find.byKey(PersonEditWorkSectionKeys.discipline),
      law,
    );

    creation.complete();
    await tester.pumpAndSettle();
    await harness.tapSave(tester);

    expect(harness.disciplines.createdObjects, hasLength(1));
    expect(harness.persons.updatedPeople.single.discipline, law);
  });

  testWidgets('a discipline whose creation finishes after its college was '
      'replaced is not chosen', (tester) async {
    const commerce = College(id: 'commerce', name: 'تجارة');
    harness = EditPersonScreenHarness(colleges: [commerce])..install();
    final creation = Completer<void>();
    harness.disciplines.saveGate = creation;
    await harness.open(
      tester,
      UpdatePerson(
        person: employed.copyWith(
          workStatus: WorkStatus.student,
          studyYear: StudyYear(order: 13, name: 'أولى جامعة'),
          college: engineering,
        ),
      ),
    );
    await createDiscipline(tester, 'محاسبة');
    await harness.chooseFrom(
      tester,
      find.byKey(PersonEditWorkSectionKeys.college),
      commerce,
    );

    creation.complete();
    await tester.pumpAndSettle();
    await harness.tapSave(tester);

    expect(harness.disciplines.createdObjects, hasLength(1));
    final saved = harness.persons.updatedPeople.single;
    expect((saved.college, saved.discipline), (commerce, null));
  });
}
