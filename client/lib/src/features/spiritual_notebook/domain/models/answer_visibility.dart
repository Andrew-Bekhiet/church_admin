import 'package:church_admin/church_admin.dart';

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

  const AnswerVisibility(this.wireName, this.label);
}
