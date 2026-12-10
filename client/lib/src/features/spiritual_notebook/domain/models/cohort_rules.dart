import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// A class's or a service's rules and the program items a rule on it may
/// hold (`GET /v1/cohorts/{id}/rules`).
class CohortRules extends Equatable {
  final List<GroupRule> rules;

  /// The program items a rule on the cohort may hold: what «قانون كامل»
  /// starts from and «بند من القانون» offers. None from an older Core that
  /// does not send them.
  final List<RuleItem>? offered;

  @override
  List<Object?> get props => [rules, offered];

  const CohortRules({required this.rules, this.offered});

  factory CohortRules.fromJson(Map<String, dynamic>? json) {
    final rawOffered = json?['offered'];

    return CohortRules(
      rules: json.itemsOf(GroupRule.fromJson),
      offered: rawOffered is List
          ? rawOffered
                .whereType<Map<String, dynamic>>()
                .map(RuleItem.fromJson)
                .toList()
          : null,
    );
  }
}
