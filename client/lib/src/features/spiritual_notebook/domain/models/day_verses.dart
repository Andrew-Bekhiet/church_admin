import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_verses.freezed.dart';
part 'day_verses.g.dart';

/// The verses of one day.
@coreModel
@coreFromJson
class DayVerses with _$DayVerses {
  static bool reads(Map<dynamic, dynamic> json) =>
      json['book'] is String &&
      json['chapter'] is int &&
      json['from_verse'] is int &&
      json['to_verse'] is int &&
      json['book_name'] is String? &&
      json['message'] is String?;

  /// For `@JsonKey(readValue:)`: verses this version cannot read are none.
  static Object? readFrom(Map<dynamic, dynamic> json, String key) =>
      switch (CoreJson.objectOrNull(json, key)) {
        final verses? when reads(verses) => verses,
        _ => null,
      };

  @JsonKey(defaultValue: '')
  final String book;

  final String? bookName;

  @JsonKey(defaultValue: 1)
  final int chapter;

  @JsonKey(defaultValue: 1)
  final int fromVerse;

  @JsonKey(defaultValue: 1)
  final int toVerse;

  final String? message;

  String get inWords => fromVerse == toVerse
      ? t.notebookVerses.passage(
          book: bookName ?? book,
          chapter: chapter,
          verse: fromVerse,
        )
      : t.notebookVerses.passageRange(
          book: bookName ?? book,
          chapter: chapter,
          from: fromVerse,
          to: toVerse,
        );

  const DayVerses({
    required this.book,
    required this.chapter,
    required this.fromVerse,
    required this.toVerse,
    this.bookName,
    this.message,
  });

  factory DayVerses.fromJson(Json json) => _$DayVersesFromJson(json);
}
