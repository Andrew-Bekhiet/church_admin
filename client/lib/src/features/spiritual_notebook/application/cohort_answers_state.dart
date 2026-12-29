import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_answers.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:equatable/equatable.dart';

sealed class CohortAnswersState extends Equatable {
  final CairoDay day;

  @override
  List<Object?> get props => [day];

  const CohortAnswersState(this.day);
}

final class CohortAnswersLoading extends CohortAnswersState {
  const CohortAnswersLoading(super.day);
}

final class CohortAnswersLoadFailed extends CohortAnswersState {
  final CoreApiException error;

  bool get canRetry => switch (error) {
    CoreNotFoundException() ||
    CoreForbiddenException() ||
    CoreFeatureDisabledException() => false,
    _ => true,
  };

  @override
  List<Object?> get props => [day, error];

  const CohortAnswersLoadFailed(super.day, this.error);
}

final class CohortAnswersLoaded extends CohortAnswersState {
  final CohortAnswers answers;

  /// By person ref; nobody whose name is not known.
  final Map<String, String> names;

  @override
  List<Object?> get props => [day, answers, names];

  const CohortAnswersLoaded(
    super.day, {
    required this.answers,
    required this.names,
  });
}
