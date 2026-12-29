import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum AnswerVisibility {
  private('private'),
  shared('shared');

  final String wireName;

  const AnswerVisibility(this.wireName);
}
