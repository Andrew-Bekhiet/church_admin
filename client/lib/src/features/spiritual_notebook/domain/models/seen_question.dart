import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'seen_question.freezed.dart';
part 'seen_question.g.dart';

/// What the servant saw over his answer: the Core refuses the write when
/// either has changed since.
@Freezed(copyWith: false, toStringOverride: false)
@coreFromAndToJson
class SeenQuestion with _$SeenQuestion {
  @JsonKey(name: 'question', defaultValue: '')
  final String text;

  @JsonKey(
    defaultValue: AnswerVisibility.private,
    unknownEnumValue: AnswerVisibility.private,
  )
  final AnswerVisibility visibility;

  const SeenQuestion({required this.text, required this.visibility});

  SeenQuestion.of(DayItem item)
    : this(text: item.seenQuestion, visibility: item.seenVisibility);

  factory SeenQuestion.fromJson(Json json) => _$SeenQuestionFromJson(json);

  Json toJson() => _$SeenQuestionToJson(this);
}
