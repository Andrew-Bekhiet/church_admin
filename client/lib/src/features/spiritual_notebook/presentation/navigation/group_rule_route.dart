part of 'package:church_admin/src/core/services/router/app_route.dart';

class GroupRuleRoute extends HomeChildRoute {
  static const String routePath = '/group_rule';

  /// The cohort whose rules it was opened from.
  final CoreCohort cohort;
  final GroupRule rule;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [cohort, rule];

  const GroupRuleRoute({required this.cohort, required this.rule});

  @override
  Widget build(BuildContext context) {
    return GroupRuleScreen(cohort: cohort, rule: rule);
  }
}
