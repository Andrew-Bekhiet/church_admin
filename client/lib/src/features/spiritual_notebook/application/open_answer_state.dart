import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:equatable/equatable.dart';

sealed class OpenAnswerState extends Equatable {
  @override
  List<Object?> get props => const [];

  @override
  bool get stringify => false;

  const OpenAnswerState();
}

final class OpenAnswerIdle extends OpenAnswerState {
  const OpenAnswerIdle();
}

final class OpenAnswerReading extends OpenAnswerState {
  final OwnAnswer answer;

  @override
  List<Object?> get props => [answer];

  const OpenAnswerReading(this.answer);
}

final class OpenAnswerReady extends OpenAnswerState {
  final QuestionToAnswer question;

  @override
  List<Object?> get props => [question];

  const OpenAnswerReady(this.question);
}

/// The day no longer holds the question.
final class OpenAnswerGone extends OpenAnswerState {
  const OpenAnswerGone();
}

final class OpenAnswerFailed extends OpenAnswerState {
  final CoreApiException error;

  @override
  List<Object?> get props => [error];

  const OpenAnswerFailed(this.error);
}
