import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/features/families/domain/models/family.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/application/person_edit/person_work_form_controller.dart';
import 'package:church_admin/src/features/people/domain/models/college.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/discipline_links.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/person_requests.dart';
import 'package:church_admin/src/features/people/domain/models/qualification.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:flutter_test/flutter_test.dart';

import 'person_form_controller_fixture.dart';

void main() {
  const bachelor = Qualification(
    id: '00000000-0000-0000-0000-0000000000a1',
    name: 'بكالوريوس',
  );
  const diploma = Qualification(id: 'diploma', name: 'دبلوم');
  const engineering = College(
    id: '00000000-0000-0000-0000-0000000000b1',
    name: 'هندسة',
  );
  const commerce = College(
    id: '00000000-0000-0000-0000-0000000000b2',
    name: 'تجارة',
  );
  const bachelorDiscipline = Discipline(
    id: 'accounting',
    name: 'محاسبة',
    qualification: bachelor,
  );
  const engineeringDiscipline = Discipline(
    id: '00000000-0000-0000-0000-0000000000d1',
    name: 'هندسة مدنية',
    college: engineering,
  );
  final graduate = Person(
    id: 'p',
    name: 'مينا',
    family: const Family(id: 'f', name: 'عائلة'),
    qualification: bachelor,
    discipline: bachelorDiscipline,
  );
  final universityStudent = Person(
    id: 'p',
    name: 'مينا',
    family: const Family(id: 'f', name: 'عائلة'),
    workStatus: WorkStatus.student,
    studyYear: StudyYear(order: 17, name: 'خامسة جامعة'),
    college: engineering,
    discipline: engineeringDiscipline,
  );

  PersonWorkFormController formOf(Person person) =>
      PersonFormControllerFixture().controllerOfUpdate(person).work;

  group('the chosen discipline', () {
    test('is cleared when its qualification is replaced by another', () {
      final form = formOf(graduate)
        ..chooseQualificationAndMaybeClearDiscipline(diploma);

      expect(form.discipline.fieldValue, isNull);
    });

    test('is cleared when its college is replaced by another', () {
      final form = formOf(universityStudent)
        ..chooseCollegeAndMaybeClearDiscipline(commerce);

      expect(form.discipline.fieldValue, isNull);
    });

    test('is cleared when its qualification is removed and another is chosen '
        'afterwards', () {
      final form = formOf(graduate)
        ..chooseQualificationAndMaybeClearDiscipline(null)
        ..chooseQualificationAndMaybeClearDiscipline(diploma);

      expect(form.discipline.fieldValue, isNull);
    });

    test('stays while its qualification is only removed', () {
      final form = formOf(graduate)
        ..chooseQualificationAndMaybeClearDiscipline(null);

      expect(form.discipline.fieldValue, bachelorDiscipline);
    });

    test('stays when the replaced qualification leaves its college', () {
      const linkedToBoth = Discipline(
        id: 'both',
        name: 'محاسبة',
        qualification: bachelor,
        college: engineering,
      );
      final form = formOf(
        universityStudent.copyWith(
          qualification: bachelor,
          discipline: linkedToBoth,
        ),
      )..chooseQualificationAndMaybeClearDiscipline(diploma);

      expect(form.discipline.fieldValue, linkedToBoth);
    });

    test('stays when a person whose qualification was never recorded gets '
        'one it is not linked to', () {
      final form = formOf(graduate.copyWith(qualification: null))
        ..chooseQualificationAndMaybeClearDiscipline(diploma);

      expect(form.discipline.fieldValue, bachelorDiscipline);
    });
  });

  group('a discipline whose creation ends late', () {
    test('is not chosen once the qualification it was created for is '
        'removed', () {
      final form = formOf(graduate.copyWith(discipline: null))
        ..chooseQualificationAndMaybeClearDiscipline(null)
        ..chooseCreatedDisciplineIfStillLinked(bachelorDiscipline);

      expect(form.discipline.fieldValue, isNull);
    });

    test('does not replace the one chosen before when the qualification is '
        'removed', () {
      const createdDiscipline = Discipline(
        id: 'finance',
        name: 'تمويل',
        qualification: bachelor,
      );
      final form = formOf(graduate)
        ..chooseQualificationAndMaybeClearDiscipline(null)
        ..chooseCreatedDisciplineIfStillLinked(createdDiscipline);

      expect(form.discipline.fieldValue, bachelorDiscipline);
    });

    test('is not chosen once the person can no longer have one', () {
      final form = formOf(graduate.copyWith(discipline: null))
        ..workStatus.setValue(WorkStatus.student)
        ..chooseCreatedDisciplineIfStillLinked(bachelorDiscipline);

      expect(form.discipline.fieldValue, isNull);
    });

    test('is not chosen for a college the person has graduated from', () {
      const collegeDiscipline = Discipline(
        id: 'civil',
        name: 'مدني',
        college: engineering,
      );
      final form = formOf(universityStudent.copyWith(discipline: null))
        ..workStatus.setValue(WorkStatus.employed)
        ..chooseQualificationAndMaybeClearDiscipline(bachelor)
        ..chooseCreatedDisciplineIfStillLinked(collegeDiscipline);

      expect(form.discipline.fieldValue, isNull);
    });

    test('is chosen while its qualification is still held', () {
      final form = formOf(graduate.copyWith(discipline: null))
        ..chooseCreatedDisciplineIfStillLinked(bachelorDiscipline);

      expect(form.discipline.fieldValue, bachelorDiscipline);
    });
  });

  group('a university student who graduates', () {
    test('is saved without touching the discipline', () {
      final form = formOf(universityStudent)
        ..workStatus.setValue(WorkStatus.employed)
        ..chooseQualificationAndMaybeClearDiscipline(bachelor);
      final update = form
          .editedVersionOf(universityStudent)
          .toUpdateInput(universityStudent);

      expect(
        (update.workStatus, update.qualificationId),
        (WorkStatus.employed.name, bachelor.id.toUuid()),
      );
      expect(update.toJson(), isNot(contains('disciplineId')));
    });

    test('keeps the discipline when the first qualification is chosen', () {
      final form = formOf(universityStudent)
        ..workStatus.setValue(WorkStatus.employed)
        ..chooseQualificationAndMaybeClearDiscipline(bachelor);

      expect(form.discipline.fieldValue, engineeringDiscipline);
    });

    test('still has the discipline when opened again, even after the '
        'qualification is replaced', () {
      final savedGraduate = universityStudent.copyWith(
        workStatus: WorkStatus.employed,
        studyYear: null,
        college: null,
        qualification: bachelor,
      );
      final reopened = formOf(savedGraduate);
      expect(reopened.discipline.fieldValue, engineeringDiscipline);

      reopened.chooseQualificationAndMaybeClearDiscipline(diploma);

      expect(reopened.discipline.fieldValue, engineeringDiscipline);
    });

    test("is still offered the college's disciplines in the same edit", () {
      final form = formOf(universityStudent)
        ..workStatus.setValue(WorkStatus.employed)
        ..chooseQualificationAndMaybeClearDiscipline(bachelor);

      expect(
        form.heldLinks.matches(engineeringDiscipline),
        isTrue,
      );
      expect(form.heldLinks.matches(bachelorDiscipline), isTrue);
    });
  });

  group('a new discipline is linked to', () {
    test('the college of a university student', () {
      final form = formOf(universityStudent.copyWith(qualification: bachelor));

      expect(
        form.linksForNewDiscipline,
        const DisciplineLinks(college: engineering),
      );
    });

    test('the qualification of a person who is not a student', () {
      final form = formOf(graduate.copyWith(college: engineering));

      expect(
        form.linksForNewDiscipline,
        const DisciplineLinks(qualification: bachelor),
      );
    });

    test('nothing while the field on screen is empty', () {
      final form = formOf(
        universityStudent.copyWith(college: null, qualification: bachelor),
      );

      expect(form.linksForNewDiscipline.isEmpty, isTrue);
    });
  });
}
