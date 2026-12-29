import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'standing_question.freezed.dart';
part 'standing_question.g.dart';

@coreModel
@coreFromJson
class StandingQuestion with _$StandingQuestion {
  @JsonKey(defaultValue: '')
  final String key;

  @JsonKey(defaultValue: '')
  final String text;

  @JsonKey(defaultValue: AnswerKind.text, unknownEnumValue: AnswerKind.text)
  final AnswerKind answerKind;

  /// Private and out of the points until the servant says otherwise.
  RuleItem get item => RuleItem(
    key: key,
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: text,
    question: RuleQuestion(
      text: text,
      answerKind: answerKind,
      visibility: AnswerVisibility.private,
      countsInPoints: false,
    ),
  );

  const StandingQuestion({
    required this.key,
    required this.text,
    required this.answerKind,
  });

  factory StandingQuestion.fromJson(Json json) =>
      _$StandingQuestionFromJson(json);
}
