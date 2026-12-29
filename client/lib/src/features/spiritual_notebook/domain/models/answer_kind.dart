import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';

@coreEnum
enum AnswerKind {
  text('text', 'كتابة'),
  verseText('verse_text', 'آية وكتابة');

  final String wireName;
  final String label;

  const AnswerKind(this.wireName, this.label);
}
