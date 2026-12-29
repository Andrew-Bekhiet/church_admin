import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_item.freezed.dart';
part 'day_item.g.dart';

@freezed
@coreFromJson
class DayItem with _$DayItem {
  @JsonKey(defaultValue: '')
  final String key;

  /// An absent type is a check; a type this version does not know counts,
  /// as the Core may add types.
  @JsonKey(
    defaultValue: CoreItemType.check,
    unknownEnumValue: CoreItemType.count,
  )
  final CoreItemType type;

  @JsonKey(defaultValue: 1)
  final int target;

  @JsonKey(defaultValue: 0)
  final int value;

  @JsonKey(defaultValue: false)
  final bool core;

  /// A free item's title, which the program does not name.
  final String? title;

  /// A reading's chapters for this day.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final ReadingSpec? reading;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final RuleQuestion? question;

  @JsonKey(readValue: DayVerses.readFrom)
  final DayVerses? verses;

  /// The signed-in servant's own; a follower's day never carries it.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final DayAnswer? answer;

  /// Who put the item in the day's rule; none from a Core that does not say.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final ItemSource? source;

  /// The target his own or the default rule gives it, when a class's or
  /// service's `add` rule raised it to [target]; none when not raised.
  final int? ownTarget;

  /// The class's or service's rule that raised [target]; none when not
  /// raised.
  @JsonKey(readValue: CoreJson.objectOrNull)
  final ItemSource? raisedBy;

  bool get isCheck => type == CoreItemType.check;

  bool get isCompleted => value >= target && target > 0;

  bool get isQuestion => key.startsWith(RuleItem.questionKeyPrefix);

  bool get isPrayer => key.startsWith(RuleItem.prayerKeyPrefix);

  RuleItemSection get section => RuleItem(
    key: key,
    type: type,
    target: target,
    core: core,
  ).section;

  DayAnswerState get answerState => switch (answer) {
    final answer? => Answered(answer),
    null when isCompleted => const AnswerWithheld(),
    null => const Unanswered(),
  };

  /// What stands above the answer and is sent back as `seen_question`.
  String get seenQuestion => answer?.questionText ?? question?.text ?? '';

  AnswerVisibility get seenVisibility =>
      answer?.visibility ?? question?.visibility ?? AnswerVisibility.private;

  const DayItem({
    required this.key,
    required this.type,
    required this.target,
    required this.value,
    required this.core,
    this.title,
    this.reading,
    this.source,
    this.ownTarget,
    this.raisedBy,
    this.question,
    this.answer,
    this.verses,
  });

  factory DayItem.fromJson(Json json) => _$DayItemFromJson(json);
}
