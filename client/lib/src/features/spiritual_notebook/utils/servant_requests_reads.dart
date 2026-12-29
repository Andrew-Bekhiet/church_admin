import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/waiting_requests.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/future_pair_wait.dart';
import 'package:collection/collection.dart';

/// The requests the bell counts and «الطلبات» lists, gathered over all the
/// servant's classes.
extension ServantRequestsReads on CoreSupervisionApi {
  /// The join and edit requests waiting in [cohorts]. A service lists its
  /// classes' requests too, so a request listed twice is kept once, with its
  /// class rather than the service.
  Future<WaitingRequests> getRequestsIn(List<CoreCohort> cohorts) async {
    final waiting = await Future.wait(cohorts.map(_requestsOf));

    return WaitingRequests(
      linkRequests: _onceEach([
        for (final (cohort, linkRequests, _) in waiting)
          for (final request in linkRequests)
            CohortRequest(cohort: cohort, request: request),
      ], (request) => request.id),
      editRequests: _onceEach([
        for (final (cohort, _, editRequests) in waiting)
          for (final request in editRequests)
            CohortRequest(cohort: cohort, request: request),
      ], (request) => request.id),
    );
  }

  Future<(CoreCohort, List<LinkRequest>, List<EditRequest>)> _requestsOf(
    CoreCohort cohort,
  ) async {
    final (linkRequests, editRequests) = await (
      getLinkRequests(cohort.id),
      getEditRequests(cohort.id),
    ).waitRethrowingFirstError();

    return (cohort, linkRequests, editRequests);
  }

  List<CohortRequest<T>> _onceEach<T>(
    List<CohortRequest<T>> requests,
    String Function(T request) idOf,
  ) => requests
      .groupListsBy((listed) => idOf(listed.request))
      .values
      .map(
        (sameRequest) =>
            sameRequest.firstWhereOrNull(
              (listed) => listed.cohort.kind != CoreCohortKind.service,
            ) ??
            sameRequest.first,
      )
      .toList();
}
