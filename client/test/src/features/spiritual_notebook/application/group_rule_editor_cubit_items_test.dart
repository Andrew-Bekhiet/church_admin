import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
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
  const visit = RuleItem(
    key: 'c_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'زيارة مريض',
  );
  const metanoia = RuleItem(
    key: 'metanoia',
    type: CoreItemType.count,
    target: 5,
    core: false,
  );
  const praying = NewCustomItem(
    title: 'صلاة للفصل',
    type: CoreItemType.count,
    target: 3,
  );
  const source = {'kind': 'cohort', 'cohort_id': 'cohort-1'};
  final rule = GroupRule.fromJson({
    'id': 'rule-1',
    'cohort_id': 'cohort-1',
    'cohort_name': 'فصل رابعة',
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': '2026-12-01',
    'can_edit': true,
    'reaches': 28,
    'current': {
      'effective_date': '2026-12-01',
      'weekdays': [
        for (int day = 0; day < 7; day++)
          {
            'weekday': day,
            'items': [
              {
                'key': 'bible',
                'type': 'count',
                'target': day == 5 ? 4 : 2,
                'core': true,
                'source': source,
              },
              if (day == 1 || day == 3)
                {
                  'key': 'prayer_prime',
                  'type': 'check',
                  'target': 1,
                  'core': true,
                  'source': source,
                },
              if (day == 2 || day == 4)
                {
                  'key': 'metanoia',
                  'type': 'count',
                  'target': day == 2 ? 10 : 20,
                  'core': false,
                  'source': source,
                },
              if (day < 3)
                {
                  'key': 'c_0a1b2c3d',
                  'type': 'check',
                  'target': 1,
                  'core': false,
                  'title': 'زيارة مريض',
                  'source': source,
                },
            ],
          },
      ],
    },
  });
  const offline = CoreNetworkException(message: 'offline');
  const acts = BibleBook(
    code: 'ACT',
    name: 'أعمال الرسل',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );

  late MockCoreGroupRulesApi groupRulesApi;
  late Completer<GroupRule> answer;

  GroupRuleEditorCubit build() => withClock(
    noon,
    () => GroupRuleEditorCubit(
      cohort: classCohort,
      offered: const [bible, prime, metanoia],
      rule: rule,
      groupRulesApi: groupRulesApi,
    ),
  );

  Future<GroupRule> edit() => groupRulesApi.editCohortRule(
    cohortId: any(named: 'cohortId'),
    ruleId: any(named: 'ruleId'),
    opId: any(named: 'opId'),
    effectiveDate: any(named: 'effectiveDate'),
    weekdays: any(named: 'weekdays'),
    endsOn: any(named: 'endsOn'),
    mode: any(named: 'mode'),
  );

  RuleEntry? entryOf(GroupRuleEditorCubit cubit, String key) => cubit
      .state
      .draft
      .entries
      .firstWhereOrNull((entry) => entry.item.key == key);

  Iterable<int>? targetsOf(GroupRuleEditorCubit cubit, String key) => cubit
      .state
      .draft
      .week
      .itemWith(key)
      ?.itemByDay
      .values
      .map((item) => item.target);

  setUpAll(() {
    registerFallbackValue(GroupRuleMode.add);
    registerFallbackValue(const KeepEndsOn());
  });

  setUp(() {
    groupRulesApi = MockCoreGroupRulesApi();
    answer = Completer<GroupRule>();
  });

  group('GroupRuleEditorCubit items', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'editing one item leaves the others at their targets, day by day',
      build: build,
      act: (cubit) =>
          cubit.editItem(const SetRuleItem(visit, {CoreWeekday.saturday})),
      verify: (cubit) =>
          expect(targetsOf(cubit, bible.key), [2, 2, 2, 2, 2, 4, 2]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a program item removed can be added again',
      build: build,
      act: (cubit) => cubit.editItem(const RemoveRuleItem(bible)),
      verify: (cubit) =>
          expect(cubit.state.draft.programItemsToAdd, const [bible]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a free item taken out stays listed, out of the rule',
      build: build,
      act: (cubit) => cubit.editItem(const RemoveRuleItem(visit)),
      verify: (cubit) =>
          expect(entryOf(cubit, visit.key), isA<OfferedRuleEntry>()),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a free item added and then taken out stays listed',
      build: build,
      act: (cubit) {
        cubit.addItem(praying);
        cubit.editItem(RemoveRuleItem(cubit.state.draft.listedItems.last));
      },
      verify: (cubit) => expect(
        cubit.state.draft.entries
            .where((entry) => entry.item.title == praying.title)
            .map((entry) => entry is HeldRuleEntry),
        [false],
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an item added and then taken out leaves nothing unsaved',
      build: build,
      act: (cubit) {
        cubit.addItem(praying);
        cubit.editItem(RemoveRuleItem(cubit.state.draft.listedItems.last));
      },
      verify: (cubit) => expect(cubit.state.hasUnsavedChanges, isFalse),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an item taken out is a change to save',
      build: build,
      act: (cubit) => cubit.editItem(const RemoveRuleItem(visit)),
      verify: (cubit) => expect(cubit.state.hasUnsavedChanges, isTrue),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'taken out and put back, each day is as it was read, with its own '
      'place and target',
      build: build,
      act: (cubit) => cubit
        ..editItem(const RemoveRuleItem(metanoia))
        ..editItem(
          const SetRuleItem(metanoia, {
            CoreWeekday.tuesday,
            CoreWeekday.thursday,
          }),
        ),
      verify: (cubit) => expect(
        [cubit.state.draft.weekdays, cubit.state.hasUnsavedChanges],
        [rule.current.weekdays, false],
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a program item put back through «ضيف بند» returns to the days it had',
      build: build,
      act: (cubit) => cubit
        ..editItem(const RemoveRuleItem(metanoia))
        ..addItem(const NewProgramItem(metanoia)),
      verify: (cubit) => expect(
        [cubit.state.draft.weekdays, cubit.state.hasUnsavedChanges],
        [rule.current.weekdays, false],
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a program item the rule never had is added on every day',
      build: () => withClock(
        noon,
        () => GroupRuleEditorCubit(
          cohort: classCohort,
          offered: const [bible, prime],
          groupRulesApi: groupRulesApi,
        ),
      ),
      act: (cubit) => cubit.addItem(const NewProgramItem(prime)),
      verify: (cubit) => expect(
        cubit.state.draft.week.itemWith(prime.key)?.days,
        WeekdaySet.everyDay.days,
      ),
    );
  });

  group('GroupRuleEditorCubit while a save is on its way', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'no item is changed',
      build: () {
        when(edit).thenAnswer((_) => answer.future);

        return build();
      },
      act: (cubit) {
        unawaited(cubit.save());
        cubit
          ..editItem(const RemoveRuleItem(bible))
          ..addItem(praying)
          ..chooseEnd(const CairoDay(year: 2026, month: 12, day: 30));
      },
      verify: (cubit) => expect(
        [cubit.state.draft.weekdays, cubit.state.draft.endsOn],
        [rule.current.weekdays, null],
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a second save is not sent',
      build: () {
        when(edit).thenAnswer((_) => answer.future);

        return build();
      },
      act: (cubit) {
        unawaited(cubit.save());
        unawaited(cubit.save());
      },
      expect: () => contains(isA<GroupRuleEditorSaving>()),
      verify: (_) => verify(edit).called(1),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'books that arrive do not end it',
      build: () {
        when(edit).thenAnswer((_) => answer.future);
        when(
          () => groupRulesApi.getBibleBooks(),
        ).thenAnswer((_) async => const [acts]);

        return build();
      },
      act: (cubit) async {
        unawaited(cubit.save());
        await cubit.loadBooks();
      },
      verify: (cubit) => expect(
        (cubit.state.isSaving, cubit.state.bibleBooks.books),
        (true, const [acts]),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an answer after the editor closed changes nothing',
      build: () {
        when(edit).thenAnswer((_) => answer.future);

        return build();
      },
      act: (cubit) async {
        final saving = cubit.save();
        await cubit.close();
        answer.complete(rule);
        await saving;
      },
      verify: (cubit) => expect(cubit.state, isA<GroupRuleEditorSaving>()),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a choice made after the editor closed is ignored',
      build: build,
      act: (cubit) async {
        await cubit.close();
        cubit.chooseEnd(const CairoDay(year: 2026, month: 12, day: 30));
      },
      verify: (cubit) => expect(cubit.state.draft.endsOn, isNull),
    );
  });

  group('GroupRuleEditorCubit, what stops a save', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'nothing is said before a save is tried',
      build: build,
      act: (cubit) => cubit.chooseEnd(
        const CairoDay(year: 2026, month: 12, day: 1),
      ),
      verify: (cubit) => expect(cubit.state.datesProblem, isNull),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a tried save says a last day before the first is a problem of the '
      'dates',
      build: build,
      act: (cubit) => cubit
        ..chooseEnd(const CairoDay(year: 2026, month: 12, day: 1))
        ..showWhatStopsSaving(),
      verify: (cubit) => expect(
        (cubit.state.datesProblem, cubit.state.itemsProblem),
        (GroupRuleDraftProblem.endsBeforeStart, null),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a tried save says an empty rule is a problem of the items',
      build: build,
      act: (cubit) => cubit
        ..editItem(const RemoveRuleItem(bible))
        ..editItem(const RemoveRuleItem(prime))
        ..editItem(const RemoveRuleItem(visit))
        ..editItem(const RemoveRuleItem(metanoia))
        ..showWhatStopsSaving(),
      verify: (cubit) => expect(
        (cubit.state.datesProblem, cubit.state.itemsProblem),
        (null, GroupRuleDraftProblem.noItems),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'why a save failed is dropped at the next edit',
      build: () {
        when(edit).thenThrow(offline);

        return build();
      },
      act: (cubit) async {
        await cubit.save();
        cubit.editItem(const RemoveRuleItem(visit));
      },
      verify: (cubit) => expect(cubit.state.saveError, isNull),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'why a save failed is kept when books arrive',
      build: () {
        when(edit).thenThrow(offline);
        when(
          () => groupRulesApi.getBibleBooks(),
        ).thenAnswer((_) async => const [acts]);

        return build();
      },
      act: (cubit) async {
        await cubit.save();
        await cubit.loadBooks();
      },
      verify: (cubit) => expect(cubit.state.saveError, offline),
    );
  });
}
