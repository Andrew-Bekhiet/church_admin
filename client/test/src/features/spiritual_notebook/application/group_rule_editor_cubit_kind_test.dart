import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

/// «زوّد بنود» or «قانون كامل»: what an edit keeps when its kind changes, and
/// what a full rule needs on each day before it can be saved.
void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const weekdays = [0, 1, 2, 3, 4, 5, 6];
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const bible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 2,
    core: true,
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const praying = NewCustomItem(
    title: 'صلاة للفصل',
    type: CoreItemType.count,
    target: 3,
  );
  final freeItem = praying.toRuleItem(newKeyHex: () => '0000abcd');
  final reading = const NewReadingItem(
    book: BibleBook(
      code: 'ACT',
      name: 'أعمال الرسل',
      chapters: 28,
      testament: BibleTestament.newTestament,
    ),
    fromChapter: 1,
    toChapter: 28,
    chaptersPerDay: 1,
  ).toRuleItem(newKeyHex: () => '0000abcd');
  final raisedBible = bible.copyWith(target: 3);

  GroupRule ruleOf(GroupRuleMode mode, List<RuleWeekday> weekdays) => GroupRule(
    id: 'rule-1',
    cohortId: classCohort.id,
    cohortName: classCohort.name,
    audiences: const [GroupAudience.members],
    mode: mode,
    startsOn: '2026-12-01',
    canEdit: true,
    reaches: 28,
    current: GroupRuleVersion(
      effectiveDate: '2026-12-01',
      weekdays: weekdays,
    ),
  );

  // A full rule: Sunday at the program's targets; Monday with the Bible
  // raised, a free item and a reading.
  final fullRule = ruleOf(GroupRuleMode.replace, [
    const RuleWeekday(
      weekday: 0,
      items: [bible, prime],
    ),
    RuleWeekday(
      weekday: 1,
      items: [raisedBible, prime, freeItem, reading],
    ),
  ]);

  GroupRuleEditorCubit buildCubit({GroupRule? rule}) => withClock(
    noon,
    () => GroupRuleEditorCubit(
      cohort: classCohort,
      rule: rule,
      offered: [bible, prime],
      groupRulesApi: MockCoreGroupRulesApi(),
    ),
  );

  List<List<String>> keysByDay(GroupRuleDraft draft) => [
    for (final day in draft.weekdays) [for (final item in day.items) item.key],
  ];

  group('GroupRuleEditorCubit, an edit that changes its kind', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'turned into «قانون كامل», it gains the program items each day lacks',
      build: () => buildCubit(
        rule: ruleOf(GroupRuleMode.add, [
          RuleWeekday(weekday: 0, items: [raisedBible]),
        ]),
      ),
      act: (cubit) => cubit.chooseMode(GroupRuleMode.replace),
      verify: (cubit) => expect(keysByDay(cubit.state.draft), [
        for (final _ in weekdays) [bible.key, prime.key],
      ]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'turned into «قانون كامل», it lists the program items it gained',
      build: () => buildCubit(
        rule: ruleOf(GroupRuleMode.add, [
          RuleWeekday(weekday: 0, items: [raisedBible]),
        ]),
      ),
      act: (cubit) => cubit.chooseMode(GroupRuleMode.replace),
      verify: (cubit) =>
          expect(cubit.state.draft.listedItems, [raisedBible, prime]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      "turned into «زوّد بنود», it drops the program items at the program's "
      'target',
      build: () => buildCubit(rule: fullRule),
      act: (cubit) => cubit.chooseMode(GroupRuleMode.add),
      verify: (cubit) => expect(keysByDay(cubit.state.draft).first, isEmpty),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'turned into «زوّد بنود», it offers again the program items it dropped',
      build: () => buildCubit(rule: fullRule),
      act: (cubit) => cubit.chooseMode(GroupRuleMode.add),
      verify: (cubit) => expect(cubit.state.draft.programItemsToAdd, [prime]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      "turned into «زوّد بنود», it keeps a program item raised above the "
      "program's target",
      build: () => buildCubit(rule: fullRule),
      act: (cubit) => cubit.chooseMode(GroupRuleMode.add),
      verify: (cubit) => expect(
        cubit.state.draft.weekdays[1].items.where(
          (item) => item.key == bible.key,
        ),
        [raisedBible],
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'turned into «زوّد بنود», it keeps its free items and readings',
      build: () => buildCubit(rule: fullRule),
      act: (cubit) => cubit.chooseMode(GroupRuleMode.add),
      verify: (cubit) => expect(
        cubit.state.draft.weekdays[1].items.where((item) => !item.core),
        [freeItem, reading],
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'turned into «زوّد بنود» and back, it has the week that was read and '
      'nothing unsaved',
      build: () => buildCubit(rule: fullRule),
      act: (cubit) => cubit
        ..chooseMode(GroupRuleMode.add)
        ..chooseMode(GroupRuleMode.replace),
      verify: (cubit) {
        final state = cubit.state as GroupRuleEditorEditing;

        expect(
          state.draft.week,
          RuleWeek.of(fullRule.latestVersion.weekdays),
        );
        expect(
          state.draft.isChangedFrom(buildCubit(rule: fullRule).state.draft),
          isFalse,
        );
      },
    );
  });

  group('GroupRuleEditorCubit, a new rule that changes its kind', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'turned back into «زوّد بنود», it keeps only its free items on each day',
      build: buildCubit,
      act: (cubit) => cubit
        ..chooseMode(GroupRuleMode.replace)
        ..addItem(praying)
        ..chooseMode(GroupRuleMode.add),
      verify: (cubit) => expect(
        [
          for (final day in cubit.state.draft.weekdays)
            [for (final item in day.items) item.title],
        ],
        [
          for (final _ in weekdays) [praying.title],
        ],
      ),
    );
  });

  group('GroupRuleEditorCubit, the core items of a full rule', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      '«قانون كامل» with a day of free items only cannot be saved',
      build: buildCubit,
      act: (cubit) => cubit
        ..chooseMode(GroupRuleMode.replace)
        ..editItem(
          const SetRuleItem(bible, {
            CoreWeekday.sunday,
            CoreWeekday.monday,
            CoreWeekday.tuesday,
            CoreWeekday.thursday,
            CoreWeekday.friday,
            CoreWeekday.saturday,
          }),
        )
        ..editItem(
          const SetRuleItem(prime, {
            CoreWeekday.sunday,
            CoreWeekday.monday,
            CoreWeekday.tuesday,
            CoreWeekday.thursday,
            CoreWeekday.friday,
            CoreWeekday.saturday,
          }),
        )
        ..addItem(praying),
      verify: (cubit) => expect(
        cubit.state.draft.problem,
        GroupRuleDraftProblem.dayWithoutCoreItem,
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      '«زوّد بنود» with free items only can be saved',
      build: buildCubit,
      act: (cubit) => cubit.addItem(praying),
      verify: (cubit) => expect(cubit.state.draft.problem, isNull),
    );
  });
}
