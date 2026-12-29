part of 'package:church_admin/src/core/services/router/app_route.dart';

class PersonAnswersRoute extends HomeChildRoute {
  static const String routePath = '/person_answers';

  final CoreCohort cohort;
  final ResolvedPersonInfo person;
  final PersonAnswersCubit answers;

  @override
  String get path => routePath;

  @override
  Json get analyticsProperties => {'cohort_kind': cohort.kind.name};

  @override
  List<Object?> get props => [cohort, person, answers];

  const PersonAnswersRoute({
    required this.cohort,
    required this.person,
    required this.answers,
  });

  @override
  Widget build(BuildContext context) =>
      PersonAnswersScreen(person: person, answers: answers);
}
