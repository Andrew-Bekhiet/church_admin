import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

sealed class RuleQuestionsState extends Equatable {
  /// What to suggest to a servant who writes a question; none until read.
  List<String> get suggestions => const [];

  @override
  List<Object?> get props => const [];

  const RuleQuestionsState();
}

final class RuleQuestionsLoading extends RuleQuestionsState {
  const RuleQuestionsLoading();
}

final class RuleQuestionsLoadFailed extends RuleQuestionsState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const RuleQuestionsLoadFailed(this.error);
}

final class RuleQuestionsLoaded extends RuleQuestionsState {
  final RuleQuestionsCatalog catalog;

  @override
  List<String> get suggestions => catalog.suggestions;

  @override
  List<Object?> get props => [catalog];

  const RuleQuestionsLoaded(this.catalog);
}
