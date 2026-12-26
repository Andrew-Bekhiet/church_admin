part of 'package:church_admin/src/core/services/router/app_route.dart';

/// «قانون <الفصل>»: a class's or a service's rules, opened from the class
/// header of «فصلي».
class CohortRulesRoute extends HomeChildRoute {
  static const String routePath = '/cohort_rules';

  final CoreCohort cohort;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {'cohort_kind': cohort.kind.name};

  @override
  List<Object?> get props => [cohort];

  const CohortRulesRoute({required this.cohort});

  @override
  Widget build(BuildContext context) {
    return CohortRulesScreen(
      cohort: cohort,
      onCreate: (offered) => GroupRuleEditorRoute(
        cohort: cohort,
        offered: offered,
      ).pushForResult<GroupRule>(context),
      onEdit: (rule, offered) => GroupRuleEditorRoute(
        cohort: cohort,
        rule: rule,
        offered: offered,
      ).pushForResult<GroupRule>(context),
      onOpen: (rule, inheritedFrom) => GroupRuleRoute(
        rule: rule,
        inheritedFrom: inheritedFrom,
      ).pushForResult<void>(context),
    );
  }
}
