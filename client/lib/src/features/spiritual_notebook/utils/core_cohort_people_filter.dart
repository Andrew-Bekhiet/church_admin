import 'package:church_admin/church_admin.dart';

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
