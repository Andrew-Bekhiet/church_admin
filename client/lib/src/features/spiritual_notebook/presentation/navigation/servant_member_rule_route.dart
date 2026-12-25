part of 'package:church_admin/src/core/services/router/app_route.dart';

class ServantMemberRuleRoute extends HomeChildRoute {
  static const String routePath = '/servant_member_rule';

  final CoreCohort cohort;
  final ResolvedPersonInfo person;
  final bool isUnlinked;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {'cohort_kind': cohort.kind.name};

  @override
  List<Object?> get props => [cohort, person, isUnlinked];

  const ServantMemberRuleRoute({
    required this.cohort,
    required this.person,
    this.isUnlinked = false,
  });

  @override
  Widget build(BuildContext context) {
    return ServantMemberRuleScreen(
      cohort: cohort,
      person: person,
      isUnlinked: isUnlinked,
    );
  }
}
