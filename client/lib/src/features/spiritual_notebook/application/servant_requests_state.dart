import 'package:church_admin/church_admin.dart';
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

/// The waiting requests of one cohort.
class ServantRequestsLoaded extends ServantRequestsState {
  final String cohortId;
  final List<LinkRequest> linkRequests;
  final List<EditRequest> editRequests;

  /// Church Admin's own record of each edit requester, by `person_ref`.
  final Map<String, ResolvedPersonInfo> directory;

  int get totalCount => linkRequests.length + editRequests.length;

  bool get hasApprovableByApproveAll =>
      linkRequests.any((r) => r.isApprovedByApproveAll);

  @override
  List<Object?> get props => [cohortId, linkRequests, editRequests, directory];

  const ServantRequestsLoaded({
    required this.cohortId,
    required this.linkRequests,
    required this.editRequests,
    required this.directory,
  });

  ServantRequestsLoaded.from(ServantRequestsLoaded loaded)
    : this(
        cohortId: loaded.cohortId,
        linkRequests: loaded.linkRequests,
        editRequests: loaded.editRequests,
        directory: loaded.directory,
      );

  ServantRequestsLoaded withoutLink(String requestId) => ServantRequestsLoaded(
    cohortId: cohortId,
    linkRequests: linkRequests.where((r) => r.id != requestId).toList(),
    editRequests: editRequests,
    directory: directory,
  );

  ServantRequestsLoaded withoutEdit(String requestId) => ServantRequestsLoaded(
    cohortId: cohortId,
    linkRequests: linkRequests,
    editRequests: editRequests.where((r) => r.id != requestId).toList(),
    directory: directory,
  );
}

/// A decision or an invite is on its way: every action waits for it.
final class ServantRequestsSubmitting extends ServantRequestsLoaded {
  ServantRequestsSubmitting.from(super.loaded) : super.from();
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
