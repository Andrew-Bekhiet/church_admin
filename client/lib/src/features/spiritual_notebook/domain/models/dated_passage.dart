import 'package:church_admin/church_admin.dart';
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
