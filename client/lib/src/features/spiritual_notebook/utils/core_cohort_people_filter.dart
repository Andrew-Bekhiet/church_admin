import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/primitive_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/classes_persons.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/persons_groups.dart';
import 'package:church_admin/src/features/data_entry/domain/models/relationships/persons_services.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';

extension CoreCohortPeopleFilter on CoreCohort {
  /// Church Admin's people of the class, service or group this cohort was
  /// synced from (`cls:`, `svc:` or `grp:` and its id); null for a servants
  /// cohort or a `ref` Church Admin did not write.
  Filter? get churchAdminPeopleFilter => switch (kind) {
    CoreCohortKind.classCohort when ref.startsWith(CoreCohort.classRefPrefix) =>
      Filter(
        PersonFields().classesRel.redirectTo(ClassesPersonsFields().classId),
        PrimitiveOperator.eq,
        ref.substring(CoreCohort.classRefPrefix.length),
      ),
    CoreCohortKind.service when ref.startsWith(CoreCohort.serviceRefPrefix) =>
      Filter(
        PersonFields().servicesRel.redirectTo(
          PersonsServicesFields().serviceId,
        ),
        PrimitiveOperator.eq,
        ref.substring(CoreCohort.serviceRefPrefix.length),
      ),
    CoreCohortKind.group when ref.startsWith(CoreCohort.groupRefPrefix) =>
      Filter(
        PersonFields().groupsRel.redirectTo(PersonsGroupsFields().groupId),
        PrimitiveOperator.eq,
        ref.substring(CoreCohort.groupRefPrefix.length),
      ),
    _ => null,
  };
}
