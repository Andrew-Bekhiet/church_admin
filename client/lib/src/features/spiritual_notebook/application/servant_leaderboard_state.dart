import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_data.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:equatable/equatable.dart';

/// The points board of one school year and period.
sealed class ServantLeaderboardState extends Equatable {
  final LeaderboardPeriod period;

  /// Null: the first year the Core offers.
  final int? studyYear;

  /// The school years with a board, as last read; kept while another loads.
  final List<int> studyYears;

  @override
  List<Object?> get props => [period, studyYear, studyYears];

  const ServantLeaderboardState({
    required this.period,
    this.studyYears = const [],
    this.studyYear,
  });
}

final class ServantLeaderboardLoading extends ServantLeaderboardState {
  const ServantLeaderboardLoading({
    required super.period,
    super.studyYear,
    super.studyYears,
  });
}

/// Follow-up is off (`spiritual_notebook_supervision`): «قريبا», and nothing
/// was asked of the Core.
final class ServantLeaderboardComingSoon extends ServantLeaderboardState {
  const ServantLeaderboardComingSoon({
    required super.period,
    super.studyYear,
    super.studyYears,
  });
}

/// 403 `feature_disabled`: the board is off for the people he follows.
final class ServantLeaderboardFeatureDisabled extends ServantLeaderboardState {
  const ServantLeaderboardFeatureDisabled({
    required super.period,
    super.studyYear,
    super.studyYears,
  });
}

final class ServantLeaderboardLoadFailed extends ServantLeaderboardState {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  const ServantLeaderboardLoadFailed(
    this.error, {
    required super.period,
    super.studyYear,
    super.studyYears,
  });
}

final class ServantLeaderboardLoaded extends ServantLeaderboardState {
  final LeaderboardData data;

  /// Church Admin's record of each row he follows, by `person_ref`.
  final Map<String, ResolvedPersonInfo> directory;

  @override
  List<Object?> get props => [...super.props, data, directory];

  ServantLeaderboardLoaded({
    required this.data,
    required this.directory,
    required super.period,
    super.studyYear,
  }) : super(studyYears: data.studyYears);
}
