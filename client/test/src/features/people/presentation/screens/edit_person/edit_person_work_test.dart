import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_dropdown_field.dart';
import 'package:church_admin/src/features/entity_kit/presentation/widgets/form_fields/advanced_single_object_selection_field.dart';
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

  Future<void> chooseWorkStatus(WidgetTester tester, WorkStatus status) async {
    final workStatusField = find.byKey(PersonEditWorkSectionKeys.workStatus);
    await harness.scrollTo(tester, workStatusField);
    await tester.tap(workStatusField);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(AdvancedDropdownFieldKeys.optionFor(status)).last,
    );
    await tester.pumpAndSettle();
  }

  setUp(() {
    harness = EditPersonScreenHarness()..install();
  });

  tearDown(defaultTearDown);

  testWidgets('an employed person is asked for the job and its description', (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: employed));

    expect(
      tester.labelIn(find.byKey(PersonEditWorkSectionKeys.job)),
      'الوظيفة',
    );
    expect(
      tester.labelIn(find.byKey(PersonEditWorkSectionKeys.jobDescription)),
      'تفاصيل الوظيفة',
    );
    expect(
      tester.labelIn(find.byKey(PersonEditWorkSectionKeys.qualification)),
      'المؤهل',
    );
  });

  testWidgets('choosing the student status asks for the study year instead '
      'of the qualification', (tester) async {
    await harness.open(tester, UpdatePerson(person: employed));

    await chooseWorkStatus(tester, WorkStatus.student);

    expect(
      tester.labelIn(find.byKey(PersonEditWorkSectionKeys.studyYear)),
      'السنة الدراسية',
    );
    expect(
      tester.labelIn(find.byKey(PersonEditWorkSectionKeys.school)),
      'المدرسة',
    );
    expect(find.byKey(PersonEditWorkSectionKeys.qualification), findsNothing);
  });

  testWidgets('choosing the student status stops asking for the job', (
    tester,
  ) async {
    await harness.open(tester, UpdatePerson(person: employed));

    await chooseWorkStatus(tester, WorkStatus.student);

    expect(find.byKey(PersonEditWorkSectionKeys.job), findsNothing);
    expect(find.byKey(PersonEditWorkSectionKeys.jobDescription), findsNothing);
  });

  testWidgets('a student in a university year is asked for the college', (
    tester,
  ) async {
    final student = employed.copyWith(
      workStatus: WorkStatus.student,
      studyYear: StudyYear(order: 13, name: 'الأولى بالجامعة'),
    );
    await harness.open(tester, UpdatePerson(person: student));

    expect(
      tester.labelIn(find.byKey(PersonEditWorkSectionKeys.college)),
      'الكلية',
    );
    expect(find.byKey(PersonEditWorkSectionKeys.school), findsNothing);
  });

  testWidgets('a working person with a qualification is asked for the '
      'discipline', (tester) async {
    await harness.open(
      tester,
      UpdatePerson(person: employed.copyWith(qualification: bachelor)),
    );

    expect(find.byKey(PersonEditWorkSectionKeys.discipline), findsOneWidget);
  });

  testWidgets('a university student with a college is asked for the '
      'discipline', (tester) async {
    final student = employed.copyWith(
      workStatus: WorkStatus.student,
      studyYear: StudyYear(order: 13, name: 'أولى جامعة'),
      college: engineering,
    );
    await harness.open(tester, UpdatePerson(person: student));

    expect(find.byKey(PersonEditWorkSectionKeys.discipline), findsOneWidget);
  });

  testWidgets('a person without a qualification or college is not asked for '
      'the discipline', (tester) async {
    await harness.open(tester, UpdatePerson(person: employed));

    expect(find.byKey(PersonEditWorkSectionKeys.qualification), findsOneWidget);
    expect(find.byKey(PersonEditWorkSectionKeys.discipline), findsNothing);
  });

  testWidgets('a recorded discipline is shown to a person without a '
      'qualification or college', (tester) async {
    await harness.open(
      tester,
      UpdatePerson(
        person: employed.copyWith(
          discipline: const Discipline(
            id: 'civil',
            name: 'هندسة مدنية',
            college: engineering,
          ),
        ),
      ),
    );

    expect(find.byKey(PersonEditWorkSectionKeys.discipline), findsOneWidget);
  });

  testWidgets('clearing the qualification of a person without a discipline '
      'stops asking for the discipline', (tester) async {
    await harness.open(
      tester,
      UpdatePerson(person: employed.copyWith(qualification: bachelor)),
    );
    final clearQualification = find.descendant(
      of: find.byKey(PersonEditWorkSectionKeys.qualification),
      matching: find.byKey(AdvancedSingleObjectSelectionFieldKeys.clearButton),
    );

    await harness.scrollTo(tester, clearQualification);
    await tester.tap(clearQualification);
    await tester.pumpAndSettle();

    expect(find.byKey(PersonEditWorkSectionKeys.discipline), findsNothing);
  });

  testWidgets('a student in a school year is not asked for the discipline', (
    tester,
  ) async {
    final student = employed.copyWith(
      workStatus: WorkStatus.student,
      studyYear: StudyYear(order: 12, name: 'ثالثة ثانوي'),
      college: engineering,
    );
    await harness.open(tester, UpdatePerson(person: student));

    expect(find.byKey(PersonEditWorkSectionKeys.school), findsOneWidget);
    expect(find.byKey(PersonEditWorkSectionKeys.discipline), findsNothing);
  });

  testWidgets('choosing the student status stops asking for the discipline', (
    tester,
  ) async {
    await harness.open(
      tester,
      UpdatePerson(person: employed.copyWith(qualification: bachelor)),
    );

    await chooseWorkStatus(tester, WorkStatus.student);

    expect(find.byKey(PersonEditWorkSectionKeys.school), findsOneWidget);
    expect(find.byKey(PersonEditWorkSectionKeys.discipline), findsNothing);
  });

  testWidgets('choosing a university year for a school student asks for the '
      'discipline', (tester) async {
    final firstUniversity = StudyYear(order: 13, name: 'أولى جامعة');
    final schoolStudent = employed.copyWith(
      workStatus: WorkStatus.student,
      studyYear: StudyYear(order: 12, name: 'ثالثة ثانوي'),
      college: engineering,
    );
    harness = EditPersonScreenHarness(studyYears: [firstUniversity])..install();
    await harness.open(tester, UpdatePerson(person: schoolStudent));
    final studyYearField = find.byKey(PersonEditWorkSectionKeys.studyYear);

    await harness.chooseFrom(tester, studyYearField, firstUniversity);

    expect(find.byKey(PersonEditWorkSectionKeys.discipline), findsOneWidget);
  });

  testWidgets('a discipline linked only to the replaced qualification is not '
      'saved', (tester) async {
    const diploma = Qualification(id: 'diploma', name: 'دبلوم');
    final graduate = employed.copyWith(
      qualification: bachelor,
      discipline: const Discipline(
        id: 'accounting',
        name: 'محاسبة',
        qualification: bachelor,
      ),
    );
    harness = EditPersonScreenHarness(qualifications: [diploma])..install();
    await harness.open(tester, UpdatePerson(person: graduate));

    await harness.chooseFrom(
      tester,
      find.byKey(PersonEditWorkSectionKeys.qualification),
      diploma,
    );
    await harness.tapSave(tester);

    final saved = harness.persons.updatedPeople.single;
    expect((saved.qualification, saved.discipline), (diploma, null));
  });

  testWidgets('the chosen work status is saved', (tester) async {
    await harness.open(tester, UpdatePerson(person: employed));

    await chooseWorkStatus(tester, WorkStatus.retired);
    await harness.tapSave(tester);

    expect(
      harness.persons.updatedPeople.single.workStatus,
      WorkStatus.retired,
    );
  });
}
