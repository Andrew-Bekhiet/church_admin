import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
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
