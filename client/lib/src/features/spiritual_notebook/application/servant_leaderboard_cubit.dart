import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ServantLeaderboardCubit extends Cubit<ServantLeaderboardState> {
  final CoreSupervisionApi _supervisionApi;
  final PersonDirectoryResolver _personResolver;
  int _loadSeq = 0;

  ServantLeaderboardCubit({
    CoreSupervisionApi? supervisionApi,
    PersonDirectoryResolver? personResolver,
    int? studyYear,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _personResolver =
           personResolver ??
           globalProviderContainer.read(personDirectoryResolverProvider),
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
