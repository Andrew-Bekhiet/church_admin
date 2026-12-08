import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// «فصلي» on the home: how the servant's class did today, from its summary.
/// Nothing reaches the Core while follow-up is off
/// (`spiritual_notebook_supervision`): the card then says «قريبا».
class ServantClassFiguresCubit extends Cubit<ServantClassFiguresState> {
  final CoreSupervisionApi _supervisionApi;
  final FeatureFlagsRepository _featureFlags;
  int _loadSeq = 0;
  StreamSubscription<CoreCohort>? _classesSubscription;

  ServantClassFiguresCubit({
    CoreSupervisionApi? supervisionApi,
    FeatureFlagsRepository? featureFlags,
  }) : _supervisionApi =
           supervisionApi ??
           globalProviderContainer.read(coreSupervisionApiProvider),
       _featureFlags = featureFlags ?? FeatureFlagsRepository.I,
       super(const ServantClassFiguresLoading());

  /// Loads each class [classes] gives, until closed.
  void followClasses(Stream<CoreCohort> classes) {
    unawaited(_classesSubscription?.cancel());
    _classesSubscription = classes.listen(
      (cohort) => unawaited(load(cohort)),
    );
  }

  Future<void> load(CoreCohort cohort) async {
    final loadId = ++_loadSeq;
    if (!_featureFlags.enableSpiritualNotebookSupervision) {
      emit(const ServantClassFiguresComingSoon());

      return;
    }
    try {
      final summary = await _supervisionApi.getCohortSummary(cohort.id);
      if (isClosed || loadId != _loadSeq) return;
      emit(ServantClassFiguresLoaded(summary));
    } on CoreApiException catch (error) {
      if (isClosed || loadId != _loadSeq) return;
      emit(ServantClassFiguresLoadFailed(error));
    }
  }

  @override
  Future<void> close() async {
    await _classesSubscription?.cancel();

    return super.close();
  }
}
