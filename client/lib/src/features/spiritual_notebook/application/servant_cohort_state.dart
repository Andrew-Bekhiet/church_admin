import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

sealed class ServantCohortState extends Equatable {
  const ServantCohortState();
}

final class ServantCohortLoading extends ServantCohortState {
  @override
  List<Object?> get props => [];

  const ServantCohortLoading();
}

final class ServantCohortLoadFailed extends ServantCohortState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantCohortLoadFailed(this.error);
}

/// One cohort's members, as the servant follows them (church-admin.md §A5).
class ServantCohortLoaded extends ServantCohortState {
  final String cohortId;
  final CohortSummary summary;

  /// Church Admin's names, by `person_ref`.
  final Map<String, ResolvedPersonInfo> directory;
  final ServantCohortFilter filter;

  /// The link requests waiting on this cohort; null when not known (a
  /// servants cohort has none, or the count could not be read).
  final int? pendingLinkRequests;

  List<CohortMemberSummary> get filteredMembers => switch (filter) {
    ServantCohortFilter.all => summary.items,
    ServantCohortFilter.needsFollowUp =>
      summary.items.where((m) => m.needsEncouragement).toList(),
    ServantCohortFilter.thirsty =>
      summary.items
          .where((m) => m.linked && m.treeThirstState.needsAttention)
          .toList(),
    ServantCohortFilter.notLinked =>
      summary.items.where((m) => !m.linked).toList(),
  };

  @override
  List<Object?> get props => [
    cohortId,
    summary,
    directory,
    filter,
    pendingLinkRequests,
  ];

  const ServantCohortLoaded({
    required this.cohortId,
    required this.summary,
    required this.directory,
    required this.filter,
    this.pendingLinkRequests,
  });

  ServantCohortLoaded.from(ServantCohortLoaded loaded)
    : this(
        cohortId: loaded.cohortId,
        summary: loaded.summary,
        directory: loaded.directory,
        filter: loaded.filter,
        pendingLinkRequests: loaded.pendingLinkRequests,
      );

  ServantCohortLoaded copyWith({ServantCohortFilter? filter}) =>
      ServantCohortLoaded(
        cohortId: cohortId,
        summary: summary,
        directory: directory,
        filter: filter ?? this.filter,
        pendingLinkRequests: pendingLinkRequests,
      );

  /// Church Admin's record of [member], or a placeholder when it has none.
  ResolvedPersonInfo personOf(CohortMemberSummary member) =>
      directory[member.personRef] ??
      ResolvedPersonInfo.unresolved(member.personRef);
}

/// «شجّع الكل» is on its way.
final class ServantCohortEncouraging extends ServantCohortLoaded {
  ServantCohortEncouraging.from(super.loaded) : super.from();
}

final class ServantCohortEncouraged extends ServantCohortLoaded {
  final EncouragementResult result;

  @override
  List<Object?> get props => [...super.props, result];

  ServantCohortEncouraged.from(super.loaded, this.result) : super.from();
}

final class ServantCohortEncourageFailed extends ServantCohortLoaded {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  ServantCohortEncourageFailed.from(super.loaded, this.error) : super.from();
}
