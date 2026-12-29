import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_action_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_requests_outcome.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_invite.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/edit_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/link_request.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:equatable/equatable.dart';

sealed class ServantRequestsState extends Equatable {
  const ServantRequestsState();
}

final class ServantRequestsLoading extends ServantRequestsState {
  @override
  List<Object?> get props => [];

  const ServantRequestsLoading();
}

final class ServantRequestsLoadFailed extends ServantRequestsState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantRequestsLoadFailed(this.error);
}

/// The requests waiting in all the servant's classes, each with its class.
class ServantRequestsLoaded extends ServantRequestsState {
  final List<CohortRequest<LinkRequest>> linkRequests;
  final List<CohortRequest<EditRequest>> editRequests;

  /// Church Admin's own record of each edit requester, by `person_ref`.
  final Map<String, ResolvedPersonInfo> directory;

  /// The class invite links made on this screen, by class id.
  final Map<String, CohortInvite> invites;

  int get totalCount => linkRequests.length + editRequests.length;

  /// The classes where approve-all has a provisional link to confirm; a join
  /// from the class link is never one.
  Set<CoreCohort> get cohortsToApproveAll => {
    for (final listed in linkRequests)
      if (listed.request.isApprovedByApproveAll) listed.cohort,
  };

  @override
  List<Object?> get props => [linkRequests, editRequests, directory, invites];

  const ServantRequestsLoaded({
    required this.linkRequests,
    required this.editRequests,
    required this.directory,
    this.invites = const {},
  });

  ServantRequestsLoaded.from(ServantRequestsLoaded loaded)
    : this(
        linkRequests: loaded.linkRequests,
        editRequests: loaded.editRequests,
        directory: loaded.directory,
        invites: loaded.invites,
      );

  ServantRequestsLoaded withoutLink(String requestId) => ServantRequestsLoaded(
    linkRequests: linkRequests
        .where((listed) => listed.request.id != requestId)
        .toList(),
    editRequests: editRequests,
    directory: directory,
    invites: invites,
  );

  ServantRequestsLoaded withoutEdit(String requestId) => ServantRequestsLoaded(
    linkRequests: linkRequests,
    editRequests: editRequests
        .where((listed) => listed.request.id != requestId)
        .toList(),
    directory: directory,
    invites: invites,
  );

  ServantRequestsLoaded withInvite(String cohortId, CohortInvite invite) =>
      ServantRequestsLoaded(
        linkRequests: linkRequests,
        editRequests: editRequests,
        directory: directory,
        invites: {...invites, cohortId: invite},
      );
}

/// A decision or an invite is on its way: every action waits for it.
final class ServantRequestsSubmitting extends ServantRequestsLoaded {
  /// What runs. It does not count in equality: a second action never starts
  /// before the list is loaded again.
  final ServantRequestsAction? action;

  ServantRequestsSubmitting.from(super.loaded, {this.action}) : super.from();
}

/// The last action went through; the screen says so once.
final class ServantRequestsActionDone extends ServantRequestsLoaded {
  final ServantRequestsOutcome outcome;

  @override
  List<Object?> get props => [...super.props, outcome];

  ServantRequestsActionDone.from(super.loaded, this.outcome) : super.from();
}

/// The last action failed; the list is what it was before it.
final class ServantRequestsActionFailed extends ServantRequestsLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  ServantRequestsActionFailed.from(super.loaded, this.error) : super.from();
}
