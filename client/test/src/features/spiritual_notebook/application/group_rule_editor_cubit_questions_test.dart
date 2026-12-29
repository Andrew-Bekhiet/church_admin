import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  const asked = RuleQuestion(
    text: 'سؤال',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.private,
    countsInPoints: false,
  );
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );

  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));

  blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
    'two questions written together take their days and two keys',
    build: () => withClock(
      noon,
      () => GroupRuleEditorCubit(
        cohort: classCohort,
        offered: const [],
        groupRulesApi: MockCoreGroupRulesApi(),
      ),
    ),
    act: (cubit) => withClock(
      noon,
      () => cubit.takeQuestions(
        const StandingQuestionsChanges(
          written: [
            NewQuestionItem(asked, days: {CoreWeekday.sunday}),
            NewQuestionItem(
              asked,
              days: {CoreWeekday.tuesday, CoreWeekday.wednesday},
            ),
          ],
        ),
      ),
    ),
    verify: (cubit) {
      expect(cubit.state.draft.week.items.map((item) => item.days), [
        {CoreWeekday.sunday},
        {CoreWeekday.tuesday, CoreWeekday.wednesday},
      ]);
      expect(
        {for (final item in cubit.state.draft.week.items) item.key},
        hasLength(2),
      );
    },
  );
}
