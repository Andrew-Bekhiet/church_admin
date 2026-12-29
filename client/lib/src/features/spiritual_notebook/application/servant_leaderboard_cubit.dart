import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_leaderboard_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The servants' points board. Nothing reaches the Core while follow-up is off
/// (`spiritual_notebook_supervision`).
class ServantLeaderboardCubit extends Cubit<ServantLeaderboardState> {
  final CoreSupervisionApi _supervisionApi;
  final PersonDirectoryResolver _personResolver;
  final FeatureFlagsRepository _featureFlags;
  int _loadSeq = 0;

  ServantLeaderboardCubit({
    CoreSupervisionApi? supervisionApi,
    PersonDirectoryResolver? personResolver,
    FeatureFlagsRepository? featureFlags,
    int? studyYear,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _personResolver =
           personResolver ??
           globalProviderContainer.read(personDirectoryResolverProvider),
       _featureFlags = featureFlags ?? FeatureFlagsRepository.I,
       super(
         ServantLeaderboardLoading(
           period: LeaderboardPeriod.year,
           studyYear: studyYear,
         ),
       );

  /// Shows [period] and [studyYear], keeping the shown ones when not given.
  /// The last choice wins over an answer still on its way.
  Future<void> load({LeaderboardPeriod? period, int? studyYear}) async {
    final loadId = ++_loadSeq;
    final targetPeriod = period ?? state.period;
    final targetYear = studyYear ?? state.studyYear;
    final studyYears = state.studyYears;
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(
        ServantLeaderboardComingSoon(
          period: targetPeriod,
          studyYear: targetYear,
          studyYears: studyYears,
        ),
      );

      return;
    }
    emit(
      ServantLeaderboardLoading(
        period: targetPeriod,
        studyYear: targetYear,
        studyYears: studyYears,
      ),
    );
    ServantLeaderboardState next;
    try {
      final data = await _supervisionApi.getLeaderboard(
        period: targetPeriod,
        studyYear: targetYear,
      );
      final directory = await _personResolver.resolveAll([
        for (final item in data.items)
          if (item.personRef case final ref?) ref,
      ]);
      next = ServantLeaderboardLoaded(
        data: data,
        directory: directory,
        period: targetPeriod,
        studyYear: data.studyYear ?? targetYear,
      );
    } on CoreFeatureDisabledException {
      next = ServantLeaderboardFeatureDisabled(
        period: targetPeriod,
        studyYear: targetYear,
        studyYears: studyYears,
      );
    } on CoreApiException catch (error) {
      next = ServantLeaderboardLoadFailed(
        error,
        period: targetPeriod,
        studyYear: targetYear,
        studyYears: studyYears,
      );
    }
    if (!isClosed && loadId == _loadSeq) emit(next);
  }
}
