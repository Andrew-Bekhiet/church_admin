part of 'package:church_admin/src/core/services/router/app_route.dart';

class StandingQuestionsRoute extends HomeChildRoute {
  static const String routePath = '/standing_questions';

  final RuleWeek saved;
  final RuleWeek week;
  final List<HeldRuleEntry> locked;
  final List<CoreCohort> knownCohorts;
  final OldAnswersNotes oldAnswers;

  @override
  String get path => routePath;

  @override
  List<Object?> get props => [saved, week, locked, knownCohorts, oldAnswers];

  const StandingQuestionsRoute({
    required this.saved,
    required this.week,
    required this.oldAnswers,
    this.locked = const [],
    this.knownCohorts = const [],
  });

  @override
  Widget build(BuildContext context) => StandingQuestionsScreen(
    saved: saved,
    week: week,
    locked: locked,
    knownCohorts: knownCohorts,
    oldAnswers: oldAnswers,
    onDone: (changes) {
      final router = context.router<AppRoute>();
      if (router.stack.last == this) unawaited(router.pop(changes));
    },
  );
}
