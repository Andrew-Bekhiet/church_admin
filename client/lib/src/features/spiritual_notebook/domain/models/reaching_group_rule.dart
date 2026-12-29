import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/utils/core_serialization_annotations.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'reaching_group_rule.freezed.dart';
part 'reaching_group_rule.g.dart';

/// A class's or service's rule that reaches a person (`group_rules` of
/// `GET /v1/people/{ref}/rule`).
@coreModel
@coreFromJson
class ReachingGroupRule with _$ReachingGroupRule {
  @JsonKey(defaultValue: '')
  final String id;

  /// A kind this version does not know adds its items.
  @JsonKey(defaultValue: GroupRuleMode.add, unknownEnumValue: GroupRuleMode.add)
  final GroupRuleMode mode;

  @JsonKey(defaultValue: '')
  final String cohortName;

  @JsonKey(defaultValue: '')
  final String startsOn;

  final String? endsOn;

  const ReachingGroupRule({
    required this.id,
    required this.mode,
    required this.cohortName,
    required this.startsOn,
    this.endsOn,
  });

  factory ReachingGroupRule.fromJson(Json json) =>
      _$ReachingGroupRuleFromJson(json);
}
