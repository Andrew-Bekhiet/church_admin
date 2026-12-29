part of 'package:church_admin/src/core/services/router/app_route.dart';

/// The answer to one question of the servant's own day; once the answer is
/// saved it closes with the day the Core returned.
class AnswerQuestionRoute extends HomeChildRoute {
  static const String routePath = '/answer_question';

  final String profileId;
  final QuestionToAnswer question;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [profileId, question];

  const AnswerQuestionRoute({
    required this.profileId,
    required this.question,
  });

  @override
  Widget build(BuildContext context) => AnswerQuestionScreen(
    profileId: profileId,
    question: question,
    onSaved: (day) {
      final router = context.router<AppRoute>();
      // A late save must not close what is over the screen, or under it.
      if (router.stack.last == this) unawaited(router.pop(day));
    },
  );
}
