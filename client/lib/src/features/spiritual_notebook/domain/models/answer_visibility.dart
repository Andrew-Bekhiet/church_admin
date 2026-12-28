import 'package:church_admin/church_admin.dart';

@coreEnum
enum AnswerVisibility {
  private('private', 'خاصة'),
  shared('shared', 'بتوصل لخدامك');

  final String wireName;

  /// What the writer of the answer is told.
  final String label;

  const AnswerVisibility(this.wireName, this.label);
}
