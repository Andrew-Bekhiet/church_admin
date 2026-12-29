import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CoreCohort', () {
    test('reads every field of the cohort the Core answers', () {
      final cohort = CoreCohort.fromJson(const {
        'id': 'cohort-1',
        'ref': 'cls:class-1',
        'name': 'فصل أولى إعدادي',
        'kind': 'class',
        'parent_ref': 'svc:service-1',
        'study_year': 7,
        'deleted': true,
        'updated_at': '2026-12-01T10:00:00Z',
      });

      expect(
        cohort,
        CoreCohort(
          id: 'cohort-1',
          ref: 'cls:class-1',
          name: 'فصل أولى إعدادي',
          kind: CoreCohortKind.classCohort,
          parentRef: 'svc:service-1',
          studyYear: 7,
          deleted: true,
          updatedAt: DateTime.utc(2026, 12, 1, 10),
        ),
      );
    });

    test('a cohort the Core answers with no fields reads as an empty '
        'class that is not deleted', () {
      expect(
        CoreCohort.fromJson(const {}),
        const CoreCohort(
          id: '',
          ref: '',
          name: '',
          kind: CoreCohortKind.classCohort,
          deleted: false,
        ),
      );
    });

    test('an update time that is not a time reads as none', () {
      final cohort = CoreCohort.fromJson(const {'updated_at': 'yesterday'});

      expect(cohort.updatedAt, isNull);
    });
  });
}
