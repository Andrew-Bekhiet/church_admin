import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_cohort_people_filter.dart';
import 'package:flutter_test/flutter_test.dart';

/// Which of Church Admin's people a Core cohort stands for, by the `ref`
/// Church Admin gave it (`cls:`, `svc:`, `grp:`).
void main() {
  group('CoreCohort.churchAdminPeopleFilter', () {
    test("a service's cohort keeps that service's people", () {
      const service = CoreCohort(
        id: 'cohort-service',
        ref: 'svc:service-1',
        name: 'ابتدائي',
        kind: CoreCohortKind.service,
        deleted: false,
      );

      expect(service.churchAdminPeopleFilter?.value, 'service-1');
    });

    test("a group's cohort keeps that group's people", () {
      const group = CoreCohort(
        id: 'cohort-group',
        ref: 'grp:group-1',
        name: 'كورال',
        kind: CoreCohortKind.group,
        deleted: false,
      );

      expect(group.churchAdminPeopleFilter?.value, 'group-1');
    });

    test('a cohort whose ref Church Admin did not write keeps no one', () {
      const foreign = CoreCohort(
        id: 'cohort-x',
        ref: 'class-4a',
        name: 'فصل رابعة',
        kind: CoreCohortKind.classCohort,
        deleted: false,
      );

      expect(foreign.churchAdminPeopleFilter, isNull);
    });
  });
}
