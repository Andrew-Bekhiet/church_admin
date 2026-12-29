import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';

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
