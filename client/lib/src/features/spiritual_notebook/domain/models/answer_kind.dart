import 'package:church_admin/church_admin.dart';

@coreEnum
enum AnswerKind {
  text('text', 'كتابة'),
  verseText('verse_text', 'آية وكتابة');

  final String wireName;
  final String label;

  const AnswerKind(this.wireName, this.label);
}
