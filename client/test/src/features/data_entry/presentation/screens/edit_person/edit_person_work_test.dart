import 'package:church_admin/src/features/data_entry/domain/models/family.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/data_entry/domain/models/work_status.dart';
import 'package:church_admin/src/features/data_entry/domain/person_edit/person_edit_intent.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/form_fields/advanced_dropdown_field.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/person/person_edit_work_section.dart';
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
