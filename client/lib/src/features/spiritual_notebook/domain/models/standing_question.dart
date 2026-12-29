import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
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
