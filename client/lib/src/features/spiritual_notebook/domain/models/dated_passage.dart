import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'dated_passage.freezed.dart';
part 'dated_passage.g.dart';

@freezed
@coreFromAndToJson
class DatedPassage with _$DatedPassage {
  static bool reads(Object? raw) =>
      raw is Map &&
      DayVerses.reads(raw) &&
      switch (raw['date']) {
        final String date => CairoDay.tryParseWire(date) != null,
        _ => false,
      };

  @JsonKey(defaultValue: '')
  final String date;

  @JsonKey(defaultValue: '')
  final String book;

  @JsonKey(includeToJson: false)
  final String? bookName;

  @JsonKey(defaultValue: 1)
  final int chapter;

  @JsonKey(defaultValue: 1)
  final int fromVerse;

  @JsonKey(defaultValue: 1)
  final int toVerse;

  @JsonKey(includeIfNull: false)
  final String? message;

  CoreWeekday? get weekday => CairoDay.tryParseWire(date)?.weekday;

  String get name => '${bookName ?? book} ${chapter.inArabicDigits}';

  String get inWords => DayVerses(
    book: book,
    bookName: bookName,
    chapter: chapter,
    fromVerse: fromVerse,
    toVerse: toVerse,
  ).inWords;

  const DatedPassage({
    required this.date,
    required this.book,
    required this.chapter,
    required this.fromVerse,
    required this.toVerse,
    this.bookName,
    this.message,
  });

  factory DatedPassage.fromJson(Json json) => _$DatedPassageFromJson(json);

  Json toWriteJson() => _$DatedPassageToJson(this);
}
