import 'package:church_admin/church_admin.dart';

abstract final class ContentFixtures {
  static ServantCohortLoaded loaded(
    CoreCohort cohort,
    List<CohortMemberSummary> members, {
    Map<String, ResolvedPersonInfo> directory = const {},
  }) => ServantCohortLoaded(
    cohortId: cohort.id,
    summary: CohortSummary(
      cohortId: cohort.id,
      day: '2026-12-01',
      items: members,
    ),
    directory: directory,
    filter: ServantCohortFilter.all,
  );
}
