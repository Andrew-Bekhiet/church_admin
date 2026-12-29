import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';

extension QuestionErrorInWords on QuestionError {
  String messageIn(Translations texts) => switch (this) {
    QuestionError.noText => texts.notebookAnswers.question.noText,
    QuestionError.textTooLong => texts.notebookAnswers.question.textTooLong(
      max: RuleQuestion.maxTextLength,
    ),
    QuestionError.noDay => texts.notebook.invalid.noDay,
  };
}
