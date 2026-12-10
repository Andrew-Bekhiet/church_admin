import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// A class's or service's rule that reaches a person (`group_rules` of
/// `GET /v1/people/{ref}/rule`).
class ReachingGroupRule extends Equatable {
  final String id;
  final GroupRuleMode mode;
  final String cohortName;
  final String startsOn;
  final String? endsOn;

  @override
  List<Object?> get props => [id, mode, cohortName, startsOn, endsOn];

  const ReachingGroupRule({
    required this.id,
    required this.mode,
    required this.cohortName,
    required this.startsOn,
    this.endsOn,
  });

  factory ReachingGroupRule.fromJson(Map<String, dynamic> json) =>
      ReachingGroupRule(
        id: json['id']?.toString() ?? '',
        mode: GroupRuleMode.fromWire(json['mode']?.toString()),
        cohortName: json['cohort_name']?.toString() ?? '',
        startsOn: json['starts_on']?.toString() ?? '',
        endsOn: json['ends_on']?.toString(),
      );
}
