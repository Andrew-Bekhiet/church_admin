import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/standing_questions_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/standing_questions_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const verse = StandingQuestion(
    key: 'q_00000001',
    text: 'أكتر آية عجبتك',
    answerKind: AnswerKind.verseText,
  );
  final asked = verse.item.copyWith(
    question: verse.item.question!.copyWith(
      visibility: AnswerVisibility.shared,
      countsInPoints: true,
    ),
  );
  final none = RuleWeek.of(const []);
  final held = none.withEdit(
    SetRuleItem(asked, const {CoreWeekday.sunday, CoreWeekday.tuesday}),
  );

  StandingQuestionsCubit open({RuleWeek? saved, RuleWeek? week}) =>
      StandingQuestionsCubit(saved: saved ?? none, week: week ?? saved ?? none);

  blocTest<StandingQuestionsCubit, StandingQuestionsState>(
    'one switched on is private, out of the points, on every day',
    build: open,
    act: (cubit) => cubit.switchOn(verse),
    verify: (cubit) => expect(cubit.state.changes.edits, [
      SetRuleQuestion(
        verse.item,
        verse.item.question!,
        WeekdaySet.everyDay.days,
      ),
    ]),
  );

  blocTest<StandingQuestionsCubit, StandingQuestionsState>(
    'switched off and on again is no change',
    build: () => open(saved: held),
    act: (cubit) => cubit
      ..switchOff(verse)
      ..switchOn(verse),
    verify: (cubit) {
      expect(cubit.state.week.itemWith(verse.key)?.days, {
        CoreWeekday.sunday,
        CoreWeekday.tuesday,
      });
      expect(cubit.state.changes.isEmpty, isTrue);
    },
  );

  final private = asked.question!.copyWith(
    visibility: AnswerVisibility.private,
  );

  blocTest<StandingQuestionsCubit, StandingQuestionsState>(
    'what was changed here stays through off and on',
    build: () => open(saved: held),
    act: (cubit) => cubit
      ..changeQuestion(verse, private)
      ..switchOff(verse)
      ..switchOn(verse),
    verify: (cubit) => expect(
      cubit.state.changes.edits.single,
      SetRuleQuestion(asked.copyWith(question: private), private, const {
        CoreWeekday.sunday,
        CoreWeekday.tuesday,
      }),
    ),
  );

  blocTest<StandingQuestionsCubit, StandingQuestionsState>(
    'one removed in the editor comes back as the saved rule has it',
    build: () => open(saved: held, week: none),
    act: (cubit) => cubit.switchOn(verse),
    verify: (cubit) => expect(
      cubit.state.changes.edits.single,
      SetRuleQuestion(asked, asked.question!, const {
        CoreWeekday.sunday,
        CoreWeekday.tuesday,
      }),
    ),
  );

  blocTest<StandingQuestionsCubit, StandingQuestionsState>(
    'a held one switched off is removed',
    build: () => open(saved: held),
    act: (cubit) => cubit.switchOff(verse),
    verify: (cubit) => expect(
      cubit.state.changes.edits.single,
      RemoveRuleItem(asked),
    ),
  );

  blocTest<StandingQuestionsCubit, StandingQuestionsState>(
    'no day left is kept to be said, and changes nothing',
    build: () => open(saved: held),
    act: (cubit) => cubit.chooseDays(verse, const {}),
    verify: (cubit) {
      expect(cubit.state.withoutDays, {verse.key});
      expect(cubit.state.week, held);
      expect(cubit.state.hasUnsavedChanges, isTrue);
    },
  );

  blocTest<StandingQuestionsCubit, StandingQuestionsState>(
    'switched off, one left without days is no longer waiting for them',
    build: () => open(saved: held),
    act: (cubit) => cubit
      ..chooseDays(verse, const {})
      ..switchOff(verse),
    verify: (cubit) => expect(cubit.state.withoutDays, isEmpty),
  );
}
