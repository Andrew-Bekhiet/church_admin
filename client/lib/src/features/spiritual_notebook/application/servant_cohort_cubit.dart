import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// The members of the cohort the servant follows: a class, a service, a
/// group or the servants of a service (church-admin.md §A5, §A13).
class ServantCohortCubit extends Cubit<ServantCohortState>
    with CoreWriteRunner<ServantCohortState> {
  final CoreSupervisionApi _supervisionApi;
  final PersonDirectoryResolver _personResolver;
  @override
  final Uuid uuid;
  int _loadSeq = 0;
  StreamSubscription<CoreCohort>? _cohortsSubscription;

  ServantCohortCubit({
    this.uuid = const Uuid(),
    CoreSupervisionApi? supervisionApi,
    PersonDirectoryResolver? personResolver,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _personResolver =
           personResolver ??
           globalProviderContainer.read(personDirectoryResolverProvider),
       super(const ServantCohortLoading());

  /// Loads each cohort [cohorts] gives, until closed.
  void followCohorts(Stream<CoreCohort> cohorts) {
    unawaited(_cohortsSubscription?.cancel());
    _cohortsSubscription = cohorts.listen(
      (cohort) => unawaited(loadCohort(cohort)),
    );
  }

  Future<void> loadCohort(CoreCohort cohort) async {
    final loadId = ++_loadSeq;
    final filter = switch (state) {
      final ServantCohortLoaded loaded => loaded.filter,
      _ => ServantCohortFilter.all,
    };
    emit(const ServantCohortLoading());
    try {
      final summary = await _supervisionApi.getCohortSummary(cohort.id);
      final directory = await _personResolver.resolveAll(
        summary.items.map((item) => item.personRef),
      );
      final pendingLinkRequests = cohort.isServantsCohort
          ? null
          : await _countLinkRequests(cohort.id);
      if (isClosed || loadId != _loadSeq) return;

      emit(
        ServantCohortLoaded(
          cohortId: cohort.id,
          summary: summary,
          directory: directory,
          filter: filter,
          pendingLinkRequests: pendingLinkRequests,
        ),
      );
    } on CoreApiException catch (error) {
      if (isClosed || loadId != _loadSeq) return;
      emit(ServantCohortLoadFailed(error));
    }
  }

  void setFilter(ServantCohortFilter filter) {
    if (state case final ServantCohortLoaded loaded
        when loaded.filter != filter) {
      emit(loaded.copyWith(filter: filter));
    }
  }

  /// Encourages every member he follows who needs it, with [text] or the
  /// stage's template (church-admin.md §A8).
  Future<void> encourageAllNeeding({String? text}) async {
    final current = state;
    if (current is! ServantCohortLoaded ||
        current is ServantCohortEncouraging) {
      return;
    }
    final loaded = ServantCohortLoaded.from(current);
    emit(ServantCohortEncouraging.from(loaded));
    await runCoreWrite(
      action: (#encourageAllNeeding, loaded.cohortId, text),
      write: (opId) => _supervisionApi.encourage(
        cohortId: loaded.cohortId,
        opId: opId,
        allNeeding: true,
        text: text,
      ),
      onSuccess: (result) => _isEncouragingOn(loaded.cohortId)
          ? ServantCohortEncouraged.from(loaded, result)
          : null,
      onFailure: (error) => _isEncouragingOn(loaded.cohortId)
          ? ServantCohortEncourageFailed.from(loaded, error)
          : null,
    );
  }

  /// Whether «شجّع الكل» on [cohortId] is still what is shown: a cohort
  /// picked meanwhile replaced it.
  bool _isEncouragingOn(String cohortId) => switch (state) {
    ServantCohortEncouraging(cohortId: final shown) => shown == cohortId,
    _ => false,
  };

  /// The «طلبات مستنياك» counter; null when it cannot be read, as the class
  /// list still shows without it.
  Future<int?> _countLinkRequests(String cohortId) async {
    try {
      return (await _supervisionApi.getLinkRequests(cohortId)).length;
    } on CoreApiException {
      return null;
    }
  }

  @override
  Future<void> close() {
    unawaited(_cohortsSubscription?.cancel());

    return super.close();
  }
}
