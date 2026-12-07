part of 'package:church_admin/src/core/services/router/app_route.dart';

/// A cohort member's page, opened through the cohort the servant follows
/// him in.
class ServantMemberRoute extends HomeChildRoute {
  static const String routePath = '/servant_member';

  final CoreCohort cohort;
  final ResolvedPersonInfo person;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {'cohort_kind': cohort.kind.name};

  @override
  List<Object?> get props => [cohort, person];

  const ServantMemberRoute({required this.cohort, required this.person});

  @override
  Widget build(BuildContext context) {
    return ServantMemberScreen(cohort: cohort, person: person);
  }
}
