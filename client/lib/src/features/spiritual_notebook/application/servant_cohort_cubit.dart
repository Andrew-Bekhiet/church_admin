import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// The members of the cohort the servant follows: a class, a service, a group
/// or the servants of a service. Nothing reaches the Core while follow-up is
/// off (`spiritual_notebook_supervision`).
class ServantCohortCubit extends Cubit<ServantCohortState>
    with CoreWriteRunner<ServantCohortState> {
  final CoreSupervisionApi _supervisionApi;
  final PersonDirectoryResolver _personResolver;
  final FeatureFlagsRepository _featureFlags;
  @override
  final Uuid uuid;
  int _loadSeq = 0;
  StreamSubscription<CoreCohort>? _cohortsSubscription;

  ServantCohortCubit({
    this.uuid = const Uuid(),
    CoreSupervisionApi? supervisionApi,
    PersonDirectoryResolver? personResolver,
    FeatureFlagsRepository? featureFlags,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _personResolver =
           personResolver ??
           globalProviderContainer.read(personDirectoryResolverProvider),
       _featureFlags = featureFlags ?? FeatureFlagsRepository.I,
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
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantCohortComingSoon());

      return;
    }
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
      if (isClosed || loadId != _loadSeq) return;

      emit(
        ServantCohortLoaded(
          cohortId: cohort.id,
          summary: summary,
          directory: directory,
          filter: filter,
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
  /// stage's template.
  Future<void> encourageAllNeeding({String? text}) async {
    final current = state;
    if (current is! ServantCohortLoaded ||
        current is ServantCohortEncouraging) {
      return;
    }
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantCohortComingSoon());

      return;
    }
    final loaded = ServantCohortLoaded.from(current);
    emit(ServantCohortEncouraging.from(loaded));
    await runCoreWrite(
      action: (#encourageAllNeeding, loaded.cohortId, text),
      content: null,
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

  // Whether «شجّع المحتاجين» on [cohortId] is still what is shown: a cohort
  // picked meanwhile replaced it.
  bool _isEncouragingOn(String cohortId) => switch (state) {
    ServantCohortEncouraging(cohortId: final shown) => shown == cohortId,
    _ => false,
  };

  @override
  Future<void> close() {
    unawaited(_cohortsSubscription?.cancel());

    return super.close();
  }
}
