import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'day_answer.freezed.dart';
part 'day_answer.g.dart';

/// Without `toString`, so an answer's words never reach a log.
@Freezed(copyWith: false, toStringOverride: false)
@coreFromJson
class DayAnswer with _$DayAnswer {
  static const int maxTextLength = 1000;

  @JsonKey(defaultValue: '')
  final String text;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final AnswerVerse? verse;

  /// As it was when first written; a later change to the question leaves it.
  @JsonKey(
    defaultValue: AnswerVisibility.private,
    unknownEnumValue: AnswerVisibility.private,
  )
  final AnswerVisibility visibility;

  /// The question as it was answered; none from an older Core.
  final String? questionText;

  const DayAnswer({
    required this.text,
    required this.visibility,
    this.verse,
    this.questionText,
  });

  factory DayAnswer.fromJson(Json json) => _$DayAnswerFromJson(json);
}
