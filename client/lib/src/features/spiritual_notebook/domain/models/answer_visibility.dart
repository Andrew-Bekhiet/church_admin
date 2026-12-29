import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum AnswerVisibility {
  private('private'),
  shared('shared');

  final String wireName;

  String get label => t.notebookAnswers.visibility(visibility: this);

  /// What a follower who writes the question is told.
  String get followerLabel => switch (this) {
    AnswerVisibility.private => label,
    AnswerVisibility.shared => t.notebookAnswers.visibilityToFollower.shared,
  };

  /// The answer to whether it reaches the servants.
  String get choiceLabel =>
      t.notebookAnswers.visibilityChoice(visibility: this);

  const AnswerVisibility(this.wireName);
}
