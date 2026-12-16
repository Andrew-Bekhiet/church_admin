import 'package:church_admin/church_admin.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'cohort_rules.freezed.dart';
part 'cohort_rules.g.dart';

/// A class's or a service's rules and the program items a rule on it may
/// hold (`GET /v1/cohorts/{id}/rules`).
@coreModel
@coreFromJson
class CohortRules with _$CohortRules {
  @JsonKey(
    name: 'items',
    readValue: CoreJson.objects,
    defaultValue: <GroupRule>[],
  )
  final List<GroupRule> rules;

  /// The program items a rule on the cohort may hold: what «قانون كامل»
  /// starts from and «بند من القانون» offers. None from an older Core that
  /// does not send them.
  @JsonKey(readValue: CoreJson.objects)
  final List<RuleItem>? offered;

  const CohortRules({required this.rules, this.offered});

  factory CohortRules.fromJson(Json json) => _$CohortRulesFromJson(json);
}
