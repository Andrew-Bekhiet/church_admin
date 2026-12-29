import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/core_api_exception_user_message.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/leaving_words.dart';

extension AnswerQuestionWords on AnswerQuestionState {
  /// What is asked before leaving words that are not saved.
  LeavingWords get leavingWords {
    final isSaving = this is AnswerQuestionSaving;

    return LeavingWords(
      title: isSaving
          ? t.notebookAnswers.leaving.savingTitle
          : t.notebookAnswers.leaving.title,
      explanation: switch (this) {
        AnswerQuestionSaving() => t.notebookAnswers.leaving.savingExplanation,

        _ when isLost => t.notebookAnswers.leaving.lost,

        _ => t.notebookAnswers.leaving.keptOnPhone,
      },
      confirmLabel: t.notebook.leaving.leave,
      cancelLabel: isSaving
          ? t.notebook.leaving.wait
          : t.notebookAnswers.leaving.goOn,
    );
  }

  /// Why the words are not saved; none while nothing refused them.
  String? get refusalInWords => switch (this) {
    AnswerQuestionSaveFailed(:final error) => switch (error) {
      CoreValidationException(:final message) =>
        t.notebookAnswers.notSaved.because(reason: message),

      CoreConflictException() => t.notebookAnswers.notSaved.saveAgain,

      _ => t.notebookAnswers.notSaved.withReason(reason: error.userMessage),
    },

    AnswerQuestionNotHeld() => t.notebookAnswers.notSaved.savedDifferently,

    AnswerQuestionChanged() => t.notebookAnswers.notSaved.questionChanged,

    AnswerQuestionDayClosed() when page.hasUnsavedWords =>
      t.notebookAnswers.notSaved.dayClosed,

    AnswerQuestionGone() when page.hasUnsavedWords =>
      t.notebookAnswers.notSaved.questionGone,

    AnswerQuestionInvalid() => t.notebookAnswers.notSaved.tooLong(
      max: DayAnswer.maxTextLength,
    ),

    AnswerQuestionRestoring() ||
    AnswerQuestionEditing() ||
    AnswerQuestionRestored() ||
    AnswerQuestionSaving() ||
    AnswerQuestionSaved() ||
    AnswerQuestionDayClosed() ||
    AnswerQuestionGone() => null,
  };

  /// What the save bar says when no refusal has to be told.
  String? get noteInWords => switch (this) {
    AnswerQuestionSaved() => t.notebookAnswers.answer.saved,
    AnswerQuestionDayClosed() when !page.hasUnsavedWords =>
      page.question.answer == null
          ? t.notebookAnswers.answer.dayClosed
          : t.notebookAnswers.answer.dayClosedAnswerSaved,
    AnswerQuestionGone() when !page.hasUnsavedWords =>
      t.notebookAnswers.answer.questionGone,
    _ when isOpen => t.notebookAnswers.answer.editableWhileOpen,
    _ => null,
  };
}
