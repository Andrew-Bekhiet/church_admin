import 'package:church_admin/src/core/services/database/string_to_uuid.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/gender.dart';
import 'package:church_admin/src/features/history/data/models/last_recorded_by_info.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/people/domain/models/discipline.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/people/domain/models/person_derived_data.dart';
import 'package:church_admin/src/features/people/domain/models/person_requests.dart';
import 'package:church_admin/src/features/people/domain/models/shammas_level.dart';
import 'package:church_admin/src/features/people/domain/models/work_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Person =>', () {
    test(
      'spiritDataUpToDate_whenRecordedDatesExceedConfiguredAge_returnsFalse',
      () {
        final now = DateTime(2026, 9, 9);
        final person = Person(
          id: 'person-id',
          name: 'الخادم',
          lastConfession: LastRecordedByInfo(
            time: now.subtract(const Duration(days: 31)),
          ),
          lastKodas: LastRecordedByInfo(
            time: now.subtract(const Duration(days: 30)),
          ),
        );

        expect(
          person.spiritDataUpToDate(
            maxAge: const Duration(days: 30),
            now: now,
          ),
          isFalse,
        );
      },
    );
  });

  group('a person whose gender changes', () {
    final shammas = Person(
      id: 'person-id',
      name: 'مينا',
      isShammas: true,
      shammasLevel: const ShammasLevel(
        order: 1,
        id: '00000000-0000-0000-0000-000000000001',
        name: 'أغنسطس',
      ),
    );

    test('to female stops being a shammas', () {
      final input = shammas
          .copyWith(gender: Gender.female)
          .toUpdateInput(shammas);

      expect((input.isShammas, input.shammasLevelId), (false, null));
    });

    test('back to male keeps being a shammas', () {
      final female = shammas.copyWith(gender: Gender.female);

      final input = shammas.toUpdateInput(female);

      expect(input.isShammas, isTrue);
    });
  });

  group('the saved discipline', () {
    const discipline = Discipline(
      id: '00000000-0000-0000-0000-000000000002',
      name: 'هندسة مدنية',
    );
    final thirdSecondary = StudyYear(order: 12, name: 'ثالثة ثانوي');
    final firstUniversity = StudyYear(order: 13, name: 'أولى جامعة');
    final employed = Person(
      id: 'person-id',
      name: 'مينا',
      discipline: discipline,
    );
    final universityStudent = employed.copyWith(
      workStatus: WorkStatus.student,
      studyYear: firstUniversity,
    );

    test('is the one chosen for a working person', () {
      final input = employed.toUpdateInput(employed.copyWith(discipline: null));

      expect(input.disciplineId, discipline.id.toUuid());
    });

    test('is the one chosen for a new university student', () {
      final input = universityStudent.toInsertInput();

      expect(input.disciplineId, discipline.id.toUuid());
    });

    test('is left alone when a working person retires', () {
      final input = employed
          .copyWith(workStatus: WorkStatus.retired)
          .toUpdateInput(employed);

      expect(input.toJson(), isNot(contains('disciplineId')));
    });

    test('is left alone when a university student starts working', () {
      final input = employed.toUpdateInput(universityStudent);

      expect(input.toJson(), isNot(contains('disciplineId')));
    });

    test('is cleared when a university student moves to a school year', () {
      final input = universityStudent
          .copyWith(studyYear: thirdSecondary)
          .toUpdateInput(universityStudent);

      expect(input.toJson(), containsPair('disciplineId', null));
    });

    test('is cleared when a working person becomes a school student', () {
      final input = employed
          .copyWith(
            workStatus: WorkStatus.student,
            studyYear: thirdSecondary,
          )
          .toUpdateInput(employed);

      expect(input.toJson(), containsPair('disciplineId', null));
    });

    test('is left alone when the study year of a student is cleared', () {
      final input = universityStudent
          .copyWith(studyYear: null, studyYearId: null)
          .toUpdateInput(universityStudent);

      expect(input.toJson(), isNot(contains('disciplineId')));
    });

    test('is left alone when a working person becomes a student whose study '
        'year is not known yet', () {
      final input = employed
          .copyWith(workStatus: WorkStatus.student)
          .toUpdateInput(employed);

      expect(input.toJson(), isNot(contains('disciplineId')));
    });

    test('is left alone when a student without a study year is renamed', () {
      final student = employed.copyWith(workStatus: WorkStatus.student);

      final input = student.copyWith(name: 'مينا جرجس').toUpdateInput(student);

      expect(input.toJson(), isNot(contains('disciplineId')));
    });

    test('is empty for a new school student', () {
      final input = universityStudent
          .copyWith(studyYear: thirdSecondary)
          .toInsertInput();

      expect(input.disciplineId, isNull);
    });
  });
}
