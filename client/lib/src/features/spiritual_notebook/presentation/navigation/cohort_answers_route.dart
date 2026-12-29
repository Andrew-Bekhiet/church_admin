part of 'package:church_admin/src/core/services/router/app_route.dart';

class CohortAnswersRoute extends HomeChildRoute {
  static const String routePath = '/cohort_answers';

  final CoreCohort cohort;
  final CohortQuestion question;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {'cohort_kind': cohort.kind.name};

  @override
  List<Object?> get props => [cohort, question];

  const CohortAnswersRoute({required this.cohort, required this.question});

  @override
  Widget build(BuildContext context) =>
      CohortAnswersScreen(cohort: cohort, question: question);
}
