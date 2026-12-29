import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum AnswerVisibility {
  private('private', 'خاصة'),
  shared('shared', 'بتوصل لخدامك');

  final String wireName;

  /// What the writer of the answer is told.
  final String label;

  /// What a follower who writes the question is told.
  String get followerLabel => switch (this) {
    AnswerVisibility.private => label,
    AnswerVisibility.shared => 'توصل للخدام',
  };

  /// The answer to whether it reaches the servants.
  String get choiceLabel => switch (this) {
    AnswerVisibility.private => 'لأ، خاصة',
    AnswerVisibility.shared => 'أيوه',
  };

  const AnswerVisibility(this.wireName, this.label);
}
