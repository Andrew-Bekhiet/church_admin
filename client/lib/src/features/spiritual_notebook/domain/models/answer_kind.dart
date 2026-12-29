import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum AnswerKind {
  text('text'),
  verseText('verse_text');

  final String wireName;

  const AnswerKind(this.wireName);
}
