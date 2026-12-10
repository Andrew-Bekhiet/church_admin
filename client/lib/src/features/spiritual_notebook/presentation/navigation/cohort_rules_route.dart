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
      onCreate: () =>
          GroupRuleEditorRoute(cohort: cohort)
              .pushForResult<GroupRule>(context),
      onEdit: (rule) => GroupRuleEditorRoute(
        cohort: cohort,
        rule: rule,
      ).pushForResult<GroupRule>(context),
    );
  }
}
