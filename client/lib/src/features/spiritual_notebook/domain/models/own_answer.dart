import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'own_answer.freezed.dart';
part 'own_answer.g.dart';

@Freezed(copyWith: false, toStringOverride: false)
@coreFromJson
class OwnAnswer with _$OwnAnswer {
  @JsonKey(defaultValue: '')
  final String day;

  @JsonKey(defaultValue: '')
  final String itemKey;

  /// As it was when answered.
  @JsonKey(defaultValue: '')
  final String questionText;

  @JsonKey(defaultValue: '')
  final String text;

  @JsonKey(readValue: CoreJson.objectOrNull)
  final AnswerVerse? verse;

  @JsonKey(
    defaultValue: AnswerVisibility.private,
    unknownEnumValue: AnswerVisibility.private,
  )
  final AnswerVisibility visibility;

  const OwnAnswer({
    required this.day,
    required this.itemKey,
    required this.questionText,
    required this.text,
    required this.visibility,
    this.verse,
  });

  factory OwnAnswer.fromJson(Json json) => _$OwnAnswerFromJson(json);
}
