import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'answer_verse.freezed.dart';
part 'answer_verse.g.dart';

@coreModel
@coreFromJson
class AnswerVerse with _$AnswerVerse {
  /// Psalm 119, the longest chapter.
  static const int maxVerse = 176;

  @JsonKey(defaultValue: '')
  final String book;

  @JsonKey(defaultValue: '')
  final String bookName;

  @JsonKey(defaultValue: 1)
  final int chapter;

  @JsonKey(defaultValue: 1)
  final int verse;

  String get inWords =>
      '${bookName.isEmpty ? book : bookName} '
      '${chapter.inArabicDigits}: ${verse.inArabicDigits}';

  const AnswerVerse({
    required this.book,
    required this.bookName,
    required this.chapter,
    required this.verse,
  });

  factory AnswerVerse.fromJson(Json json) => _$AnswerVerseFromJson(json);

  Json toWriteJson() => {'book': book, 'chapter': chapter, 'verse': verse};
}
