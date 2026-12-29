import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';

enum QuestionError {
  noText,
  textTooLong,
  noDay;

  String get message => switch (this) {
    noText => t.notebookAnswers.question.noText,
    textTooLong => t.notebookAnswers.question.textTooLong(
      max: RuleQuestion.maxTextLength,
    ),
    noDay => t.notebook.invalid.noDay,
  };
}
