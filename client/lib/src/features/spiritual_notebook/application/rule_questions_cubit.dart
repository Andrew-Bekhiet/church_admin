import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/rule_questions_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Core's standing questions and its suggestions, for the screens that
/// write a rule.
class RuleQuestionsCubit extends Cubit<RuleQuestionsState> {
  final CoreQuestionsApi _questionsApi;

  RuleQuestionsCubit({CoreQuestionsApi? questionsApi})
    : _questionsApi =
          questionsApi ??
          globalProviderContainer.read(coreQuestionsApiProvider),
      super(const RuleQuestionsLoading());

  Future<void> loadAgainIfFailed() async {
    if (state is RuleQuestionsLoadFailed) await load();
  }

  Future<void> load() async {
    emit(const RuleQuestionsLoading());
    RuleQuestionsState read;
    try {
      read = RuleQuestionsLoaded(await _questionsApi.getRuleQuestions());
    } on CoreApiException catch (error) {
      read = RuleQuestionsLoadFailed(error);
    }
    if (!isClosed) emit(read);
  }
}
