part of 'package:church_admin/src/core/services/router/app_route.dart';

class OwnAnswersRoute extends HomeChildRoute {
  static const String routePath = '/servant_own_answers';

  final String profileId;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [profileId];

  const OwnAnswersRoute({required this.profileId});

  @override
  Widget build(BuildContext context) => CoreSessionGate(
    title: Translations.of(context).notebookAnswers.own.title,
    child: OwnAnswersScreen(
      profileId: profileId,
      onOpenQuestion: (question) => AnswerQuestionRoute(
        profileId: profileId,
        question: question,
      ).pushForResult<DayView>(context),
    ),
  );
}
