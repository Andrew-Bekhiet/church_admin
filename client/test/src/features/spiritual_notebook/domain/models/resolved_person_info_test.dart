import 'package:church_admin/src/features/data_entry/domain/models/class.dart';
import 'package:church_admin/src/features/data_entry/domain/models/group.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ResolvedPersonInfo', () {
    const service = Service(id: 'service-1', name: 'ابتدائي');
    final cls = Class(id: 'class-1', name: 'رابعة', serviceId: service.id);
    const group = Group(id: 'group-1', name: 'كورال');

    test("a Church Admin person's cohort refs are his classes, their "
        'services, his services and his groups', () {
      final person = Person(
        id: 'person-1',
        name: 'مينا عادل',
        classes: [cls],
        groups: const [group],
      );

      expect(ResolvedPersonInfo.fromPerson(person).cohortRefs, {
        'cls:${cls.id}',
        'svc:${service.id}',
        'grp:${group.id}',
      });
    });

    test('his class is picked before the service holding it', () {
      const person = ResolvedPersonInfo(
        personRef: 'person-1',
        displayName: 'مينا عادل',
        cohortRefs: {'cls:class-1', 'svc:service-1'},
      );
      const serviceCohort = CoreCohort(
        id: 'core-service',
        ref: 'svc:service-1',
        name: 'ابتدائي',
        kind: CoreCohortKind.service,
        deleted: false,
      );
      const classCohort = CoreCohort(
        id: 'core-class',
        ref: 'cls:class-1',
        name: 'رابعة',
        kind: CoreCohortKind.classCohort,
        parentRef: 'svc:service-1',
        deleted: false,
      );

      expect(person.cohortIn(const [serviceCohort, classCohort]), classCohort);
    });

    test('none of his cohorts among the followed ones gives none', () {
      const person = ResolvedPersonInfo(
        personRef: 'person-1',
        displayName: 'مينا عادل',
        cohortRefs: {'cls:class-1'},
      );
      const otherClass = CoreCohort(
        id: 'core-class-2',
        ref: 'cls:class-2',
        name: 'خامسة',
        kind: CoreCohortKind.classCohort,
        deleted: false,
      );

      expect(person.cohortIn(const [otherClass]), isNull);
    });

    test("a servant with view on his class's service may follow him", () {
      const person = ResolvedPersonInfo(
        personRef: 'person-1',
        displayName: 'مينا عادل',
        cohortRefs: {'cls:class-1', 'svc:service-1'},
      );
      const role = CoreUserRole(
        isPriest: false,
        churchWide: {},
        byCohortRef: {
          'svc:service-1': {CoreServantPermission.view},
        },
      );

      expect(person.mayBeFollowedBy(role), isTrue);
    });

    test('a servant of another service may not follow him', () {
      const person = ResolvedPersonInfo(
        personRef: 'person-1',
        displayName: 'مينا عادل',
        cohortRefs: {'cls:class-1', 'svc:service-1'},
      );
      const role = CoreUserRole(
        isPriest: false,
        churchWide: {},
        byCohortRef: {
          'svc:service-2': {CoreServantPermission.view},
        },
      );

      expect(person.mayBeFollowedBy(role), isFalse);
    });
  });
}
