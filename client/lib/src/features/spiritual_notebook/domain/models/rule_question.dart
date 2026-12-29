import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_text.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_question.freezed.dart';
part 'rule_question.g.dart';

@freezed
@coreFromJson
class RuleQuestion with _$RuleQuestion {
  static const int maxTextLength = 200;

  static bool takesText(String text) => text.fitsCoreLength(maxTextLength);

  @JsonKey(defaultValue: '')
  final String text;

  @JsonKey(defaultValue: AnswerKind.text, unknownEnumValue: AnswerKind.text)
  final AnswerKind answerKind;

  /// Private when unknown, so nothing is promised to reach anyone.
  @JsonKey(
    defaultValue: AnswerVisibility.private,
    unknownEnumValue: AnswerVisibility.private,
  )
  final AnswerVisibility visibility;

  @JsonKey(defaultValue: false)
  final bool countsInPoints;

  const RuleQuestion({
    required this.text,
    required this.answerKind,
    required this.visibility,
    required this.countsInPoints,
  });

  factory RuleQuestion.fromJson(Json json) => _$RuleQuestionFromJson(json);

  /// The Core itself fills the text and the kind of a standing question.
  Json toWriteJson({required bool isStanding}) => {
    if (!isStanding) ...{
      'text': text.asCoreKeeps,
      'answer_kind': answerKind.wireName,
    },
    'visibility': visibility.wireName,
    'counts_in_points': countsInPoints,
  };
}
