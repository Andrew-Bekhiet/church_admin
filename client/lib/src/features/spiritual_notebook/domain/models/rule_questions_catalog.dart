import 'package:church_admin/church_admin.dart';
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
