import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_text.dart';

extension RuleQuestionNotes on RuleQuestion {
  /// What stays of the answers already written under [before] once this is
  /// asked from [from]: each keeps its words and its reader. None when
  /// neither changes.
  String? noteOnAnswersOf(
    RuleQuestion before, {
    required CairoDay from,
    required CairoDay today,
  }) {
    final since = from.inWordsFrom(today);
    final notes = [
      switch ((before.visibility, visibility)) {
        (AnswerVisibility.shared, AnswerVisibility.private) =>
          t.notebookAnswers.question.sharedStaysShared(since: since),
        (AnswerVisibility.private, AnswerVisibility.shared) =>
          t.notebookAnswers.question.privateStaysPrivate(since: since),
        _ => null,
      },
      if (before.text.asCoreKeeps != text.asCoreKeeps)
        t.notebookAnswers.question.oldAnswersStay,
    ].nonNulls;

    return notes.isEmpty ? null : notes.join(' ');
  }
}
