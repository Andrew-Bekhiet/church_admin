import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';

extension AnswerVisibilityInWords on AnswerVisibility {
  /// What a follower who writes the question is told.
  String followerLabelIn(Translations texts) => switch (this) {
    AnswerVisibility.private => texts.notebookAnswers.visibility(
      visibility: this,
    ),
    AnswerVisibility.shared =>
      texts.notebookAnswers.visibilityToFollower.shared,
  };
}
