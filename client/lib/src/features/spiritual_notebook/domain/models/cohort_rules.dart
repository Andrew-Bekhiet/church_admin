import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_json.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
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

  /// The program items a rule on the cohort may hold: what a full rule
  /// starts from.
  @JsonKey(readValue: CoreJson.objects, defaultValue: <RuleItem>[])
  final List<RuleItem> offered;

  const CohortRules({required this.rules, required this.offered});

  factory CohortRules.fromJson(Json json) => _$CohortRulesFromJson(json);
}
