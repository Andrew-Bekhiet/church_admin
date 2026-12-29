import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/encouragement_result.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:equatable/equatable.dart';

sealed class ServantCohortState extends Equatable {
  const ServantCohortState();
}

final class ServantCohortLoading extends ServantCohortState {
  @override
  List<Object?> get props => [];

  const ServantCohortLoading();
}

/// Follow-up is off (`spiritual_notebook_supervision`): «قريبا», and nothing
/// was asked of the Core.
final class ServantCohortComingSoon extends ServantCohortState {
  @override
  List<Object?> get props => [];

  const ServantCohortComingSoon();
}

final class ServantCohortLoadFailed extends ServantCohortState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const ServantCohortLoadFailed(this.error);
}

/// One cohort's members, as the servant follows them.
class ServantCohortLoaded extends ServantCohortState {
  final String cohortId;
  final CohortSummary summary;

  /// Church Admin's names, by `person_ref`.
  final Map<String, ResolvedPersonInfo> directory;
  final ServantCohortFilter filter;

  List<CohortMemberSummary> get filteredMembers => switch (filter) {
    ServantCohortFilter.all => summary.items,
    ServantCohortFilter.thirsty =>
      summary.items.where((m) => m.isThirsty).toList(),
    ServantCohortFilter.notCompletedToday =>
      summary.items.where((m) => m.linked && !m.completedToday).toList(),
    ServantCohortFilter.needsFollowUp =>
      summary.items.where((m) => m.needsEncouragement).toList(),
    ServantCohortFilter.notLinked =>
      summary.items.where((m) => !m.linked).toList(),
  };

  @override
  List<Object?> get props => [
    cohortId,
    summary,
    directory,
    filter,
  ];

  const ServantCohortLoaded({
    required this.cohortId,
    required this.summary,
    required this.directory,
    required this.filter,
  });

  ServantCohortLoaded.from(ServantCohortLoaded loaded)
    : this(
        cohortId: loaded.cohortId,
        summary: loaded.summary,
        directory: loaded.directory,
        filter: loaded.filter,
      );

  ServantCohortLoaded copyWith({ServantCohortFilter? filter}) =>
      ServantCohortLoaded(
        cohortId: cohortId,
        summary: summary,
        directory: directory,
        filter: filter ?? this.filter,
      );

  /// Church Admin's record of [member]; for someone who joined from a class
  /// link and is not in Church Admin, the name he wrote; else a placeholder.
  ResolvedPersonInfo personOf(CohortMemberSummary member) => switch (member) {
    CohortMemberSummary(isCoreOnlyPerson: true, :final displayName?) =>
      ResolvedPersonInfo(
        personRef: member.personRef,
        displayName: displayName,
      ),
    _ =>
      directory[member.personRef] ??
          ResolvedPersonInfo.unresolved(member.personRef),
  };
}

/// «شجّع المحتاجين» is on its way.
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
