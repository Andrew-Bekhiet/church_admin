import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// Where one item of a rule or a day comes from (`source`), or where a
/// person's full rule comes from (`full_rule_source`).
class ItemSource extends Equatable {
  final RuleSource kind;

  /// The class or service whose rule it is, when [kind] is
  /// [RuleSource.cohort].
  final String? cohortId;
  final String? cohortName;
  final String? ruleId;
  final String? setByName;

  @override
  List<Object?> get props => [kind, cohortId, cohortName, ruleId, setByName];

  const ItemSource({
    required this.kind,
    this.cohortId,
    this.cohortName,
    this.ruleId,
    this.setByName,
  });

  factory ItemSource.fromJson(Map<String, dynamic> json) => ItemSource(
    kind:
        RuleSource.values.firstWhereOrNull((v) => v.wireName == json['kind']) ??
        RuleSource.program,
    cohortId: json['cohort_id']?.toString(),
    cohortName: json['cohort_name']?.toString(),
    ruleId: json['rule_id']?.toString(),
    setByName: json['set_by_name']?.toString(),
  );
}
