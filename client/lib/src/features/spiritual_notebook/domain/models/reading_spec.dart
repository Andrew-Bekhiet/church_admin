import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reading_spec.freezed.dart';
part 'reading_spec.g.dart';

/// A reading from the Bible in a rule (an item whose key starts with `r_`).
///
/// On a day it holds that day's chapters; in a rule, the whole range and
/// the day it starts, which a save sends back unchanged.
@freezed
@coreFromAndToJson
class ReadingSpec with _$ReadingSpec {
  /// The most chapters a day a reading may ask.
  static const int maxChaptersPerDay = 10;

  /// The book's code, such as `ACT`.
  @JsonKey(defaultValue: '')
  final String book;

  /// The book's Arabic name, which the Core sends and never reads back.
  @JsonKey(includeToJson: false)
  final String? bookName;

  @JsonKey(defaultValue: 1)
  final int fromChapter;

  @JsonKey(defaultValue: 1)
  final int toChapter;

  /// The first day of the reading (`YYYY-MM-DD`). A day's reading has none,
  /// and a new reading sent without it starts on the rule's first day.
  @JsonKey(includeIfNull: false)
  final String? startDate;

  const ReadingSpec({
    required this.book,
    required this.fromChapter,
    required this.toChapter,
    this.bookName,
    this.startDate,
  });

  factory ReadingSpec.fromJson(Json json) => _$ReadingSpecFromJson(json);

  /// The reading as the Core takes it in a written rule.
  Json toWriteJson() => _$ReadingSpecToJson(this);
}
