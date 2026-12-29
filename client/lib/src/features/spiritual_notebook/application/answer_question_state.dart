import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:equatable/equatable.dart';

sealed class AnswerQuestionState extends Equatable {
  final AnswerQuestionPage page;

  /// Whether the words can still be changed and sent.
  bool get isOpen => true;

  /// Whether the words can never be sent from here any more.
  bool get isLost => false;

  @override
  bool get stringify => false;

  @override
  List<Object?> get props => [page];

  const AnswerQuestionState(this.page);
}

/// The phone has not said yet what it keeps: typed over, that would be lost.
final class AnswerQuestionRestoring extends AnswerQuestionState {
  @override
  bool get isOpen => false;

  const AnswerQuestionRestoring(super.page);
}

final class AnswerQuestionEditing extends AnswerQuestionState {
  const AnswerQuestionEditing(super.page);
}

/// The words kept on the phone are back: the fields take them.
final class AnswerQuestionRestored extends AnswerQuestionState {
  const AnswerQuestionRestored(super.page);
}

final class AnswerQuestionSaving extends AnswerQuestionState {
  @override
  bool get isOpen => false;

  const AnswerQuestionSaving(super.page);
}

final class AnswerQuestionSaved extends AnswerQuestionState {
  /// The day as the Core returned it, holding the answer.
  final DayView day;

  @override
  List<Object?> get props => [page, day];

  const AnswerQuestionSaved(super.page, this.day);
}

final class AnswerQuestionSaveFailed extends AnswerQuestionState {
  final CoreApiException error;

  @override
  List<Object?> get props => [page, error];

  const AnswerQuestionSaveFailed(super.page, this.error);
}

/// The words cannot be sent as they are: empty, or too long.
final class AnswerQuestionInvalid extends AnswerQuestionState {
  const AnswerQuestionInvalid(super.page);
}

/// The Core answered, and what it holds is not what was sent.
final class AnswerQuestionNotHeld extends AnswerQuestionState {
  const AnswerQuestionNotHeld(super.page);
}

/// The question or its reader changed before the words arrived.
final class AnswerQuestionChanged extends AnswerQuestionState {
  const AnswerQuestionChanged(super.page);
}

final class AnswerQuestionDayClosed extends AnswerQuestionState {
  @override
  bool get isOpen => false;

  @override
  bool get isLost => true;

  const AnswerQuestionDayClosed(super.page);
}

final class AnswerQuestionGone extends AnswerQuestionState {
  @override
  bool get isOpen => false;

  @override
  bool get isLost => true;

  const AnswerQuestionGone(super.page);
}
