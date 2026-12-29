import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rule_questions_catalog.freezed.dart';
part 'rule_questions_catalog.g.dart';

@coreModel
@coreFromJson
class RuleQuestionsCatalog with _$RuleQuestionsCatalog {
  @JsonKey(
    name: 'items',
    readValue: CoreJson.objects,
    defaultValue: <StandingQuestion>[],
  )
  final List<StandingQuestion> standing;

  /// Starts for a servant who writes his own.
  @JsonKey(defaultValue: <String>[])
  final List<String> suggestions;

  const RuleQuestionsCatalog({
    required this.standing,
    required this.suggestions,
  });

  factory RuleQuestionsCatalog.fromJson(Json json) =>
      _$RuleQuestionsCatalogFromJson(json);
}
