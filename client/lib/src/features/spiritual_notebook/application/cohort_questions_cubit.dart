import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CohortQuestionsCubit extends Cubit<CohortQuestionsState> {
  final CoreQuestionsApi _questionsApi;
  int _loadSeq = 0;

  CohortQuestionsCubit({CoreQuestionsApi? questionsApi})
    : _questionsApi =
          questionsApi ??
          globalProviderContainer.read(coreQuestionsApiProvider),
      super(const CohortQuestionsLoading());

  Future<void> load(CoreCohort cohort) async {
    final loadId = ++_loadSeq;
    emit(const CohortQuestionsLoading());
    CohortQuestionsState next;
    try {
      next = CohortQuestionsLoaded(
        await _questionsApi.getCohortQuestions(cohort.id),
      );
    } on CoreFeatureDisabledException {
      next = const CohortQuestionsFeatureDisabled();
    } on CoreApiException catch (error) {
      next = CohortQuestionsLoadFailed(error);
    }
    if (!isClosed && loadId == _loadSeq) emit(next);
  }
}
