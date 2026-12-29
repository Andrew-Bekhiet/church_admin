import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:equatable/equatable.dart';

sealed class CohortQuestionsState extends Equatable {
  @override
  List<Object?> get props => const [];

  const CohortQuestionsState();
}

final class CohortQuestionsLoading extends CohortQuestionsState {
  const CohortQuestionsLoading();
}

final class CohortQuestionsFeatureDisabled extends CohortQuestionsState {
  const CohortQuestionsFeatureDisabled();
}

final class CohortQuestionsLoadFailed extends CohortQuestionsState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const CohortQuestionsLoadFailed(this.error);
}

final class CohortQuestionsLoaded extends CohortQuestionsState {
  final List<CohortQuestion> questions;

  @override
  List<Object?> get props => [questions];

  const CohortQuestionsLoaded(this.questions);
}
