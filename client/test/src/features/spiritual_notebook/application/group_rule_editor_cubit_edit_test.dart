import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_book.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/bible_testament.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/ends_on_change.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

/// «تعديل»: the version an edit opens on, and what saving it sends to the
/// Core.
void main() {
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const today = CairoDay(year: 2026, month: 12, day: 10);

  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
    canSetRule: true,
  );
  const acts = BibleBook(
    code: 'ACT',
    name: 'أعمال الرسل',
    chapters: 28,
    testament: BibleTestament.newTestament,
  );
  const readingActs = NewReadingItem(
    book: acts,
    fromChapter: 1,
    toChapter: 28,
    chaptersPerDay: 1,
  );
  const metanoia = RuleItem(
    key: 'metanoia',
    type: CoreItemType.count,
    target: 10,
    core: false,
  );
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const savedRule = GroupRule(
    id: 'rule-1',
    cohortId: 'cohort-1',
    cohortName: 'فصل رابعة',
    audiences: [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: '2026-12-10',
    canEdit: true,
    reaches: 28,
    current: GroupRuleVersion(effectiveDate: '2026-12-10', weekdays: []),
  );
  final datedRule = GroupRule(
    id: 'rule-1',
    cohortId: 'cohort-1',
    cohortName: 'فصل رابعة',
    audiences: const [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: '2026-12-01',
    endsOn: '2026-12-31',
    canEdit: true,
    reaches: 28,
    current: const GroupRuleVersion(
      effectiveDate: '2026-12-01',
      weekdays: [
        RuleWeekday(weekday: 0, items: [prime]),
      ],
    ),
    next: GroupRuleVersion(
      effectiveDate: '2026-12-20',
      weekdays: [
        for (final day in [0, 1, 2, 3, 4, 5, 6])
          RuleWeekday(weekday: day, items: const [metanoia]),
      ],
    ),
  );

  late MockCoreGroupRulesApi groupRulesApi;

  GroupRuleEditorCubit buildCubit({
    GroupRule? rule,
    List<RuleItem> offered = const [],
  }) => withClock(
    noon,
    () => GroupRuleEditorCubit(
      cohort: classCohort,
      rule: rule,
      offered: offered,
      groupRulesApi: groupRulesApi,
    ),
  );

  void answerEdit() => when(
    () => groupRulesApi.editCohortRule(
      cohortId: any(named: 'cohortId'),
      ruleId: any(named: 'ruleId'),
      opId: any(named: 'opId'),
      effectiveDate: any(named: 'effectiveDate'),
      weekdays: any(named: 'weekdays'),
      endsOn: any(named: 'endsOn'),
      mode: any(named: 'mode'),
    ),
  ).thenAnswer((_) async => savedRule);

  /// What the edit sent: the effective date, the last day and the kind.
  (Object?, Object?, Object?) capturedEdit() {
    final captured = verify(
      () => groupRulesApi.editCohortRule(
        cohortId: classCohort.id,
        ruleId: datedRule.id,
        opId: any(named: 'opId'),
        effectiveDate: captureAny(named: 'effectiveDate'),
        weekdays: any(named: 'weekdays'),
        endsOn: captureAny(named: 'endsOn'),
        mode: captureAny(named: 'mode'),
      ),
    ).captured;

    // Captured in the order editCohortRule declares them: the kind before
    // the last day.
    return (captured[0], captured[2], captured[1]);
  }

  setUpAll(() {
    registerFallbackValue(GroupRuleMode.add);
    registerFallbackValue(const KeepEndsOn());
  });

  setUp(() => groupRulesApi = MockCoreGroupRulesApi());

  group('GroupRuleEditorCubit, editing a rule', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'opens with its latest version, from the day that version starts',
      build: () => buildCubit(rule: datedRule),
      verify: (cubit) {
        expect(cubit.state.draft.listedItems, [metanoia]);
        expect(
          (cubit.state.draft.startsOn, cubit.state.draft.endsOn),
          (
            const CairoDay(year: 2026, month: 12, day: 20),
            const CairoDay(year: 2026, month: 12, day: 31),
          ),
        );
      },
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'saves a new version of the same rule from the chosen day, of its '
      'kind and keeping its last day',
      build: () {
        answerEdit();

        return buildCubit(rule: datedRule);
      },
      act: (cubit) => withClock(noon, () async {
        cubit.chooseStart(today);
        await cubit.save();
      }),
      verify: (_) => expect(capturedEdit(), (
        today.wire,
        const KeepEndsOn(),
        GroupRuleMode.add,
      )),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'opens with the kind of the version it opens',
      build: () => buildCubit(
        rule: GroupRule(
          id: datedRule.id,
          cohortId: datedRule.cohortId,
          cohortName: datedRule.cohortName,
          audiences: datedRule.audiences,
          mode: GroupRuleMode.add,
          startsOn: datedRule.startsOn,
          canEdit: true,
          reaches: datedRule.reaches,
          current: datedRule.current,
          next: GroupRuleVersion(
            effectiveDate: '2026-12-20',
            weekdays: datedRule.next?.weekdays ?? const [],
            mode: GroupRuleMode.replace,
          ),
        ),
      ),
      verify: (cubit) => expect(cubit.state.draft.mode, GroupRuleMode.replace),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'sends the new kind when he changes it',
      build: () {
        answerEdit();

        // «قانون كامل» needs a core item on each day that has items.
        return buildCubit(rule: datedRule, offered: const [prime]);
      },
      act: (cubit) async {
        cubit.chooseMode(GroupRuleMode.replace);
        await cubit.save();
      },
      verify: (_) => expect(capturedEdit().$3, GroupRuleMode.replace),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'changing the kind keeps the items of the version',
      build: () => buildCubit(rule: datedRule),
      act: (cubit) => cubit.chooseMode(GroupRuleMode.replace),
      verify: (cubit) => expect(cubit.state.draft.listedItems, [metanoia]),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'making a dated rule open clears its last day',
      build: () {
        answerEdit();

        return buildCubit(rule: datedRule);
      },
      act: (cubit) async {
        cubit.chooseEnd(null);
        await cubit.save();
      },
      verify: (_) => expect(capturedEdit().$2, const ClearEndsOn()),
    );
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an edit that keeps its kind sends the kind of the version it opened',
      build: () {
        answerEdit();

        return buildCubit(
          rule: GroupRule(
            id: datedRule.id,
            cohortId: datedRule.cohortId,
            cohortName: datedRule.cohortName,
            audiences: datedRule.audiences,
            mode: GroupRuleMode.add,
            startsOn: datedRule.startsOn,
            canEdit: true,
            reaches: datedRule.reaches,
            current: GroupRuleVersion(
              effectiveDate: datedRule.current.effectiveDate,
              weekdays: datedRule.current.weekdays,
              mode: GroupRuleMode.replace,
            ),
          ),
        );
      },
      act: (cubit) => cubit.save(),
      verify: (_) => expect(capturedEdit().$3, GroupRuleMode.replace),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an edit sends a reading it already had back with its own first day',
      build: () {
        answerEdit();
        final reading = readingActs
            .toRuleItem(newKeyHex: () => '0000abcd')
            .withReadingStart(datedRule.startsOn);

        return buildCubit(
          rule: GroupRule(
            id: datedRule.id,
            cohortId: datedRule.cohortId,
            cohortName: datedRule.cohortName,
            audiences: datedRule.audiences,
            mode: GroupRuleMode.add,
            startsOn: datedRule.startsOn,
            canEdit: true,
            reaches: datedRule.reaches,
            current: GroupRuleVersion(
              effectiveDate: datedRule.startsOn,
              weekdays: [
                RuleWeekday(weekday: 0, items: [reading]),
              ],
            ),
          ),
        );
      },
      act: (cubit) => withClock(noon, cubit.save),
      verify: (_) {
        final weekdays =
            verify(
                  () => groupRulesApi.editCohortRule(
                    cohortId: classCohort.id,
                    ruleId: datedRule.id,
                    opId: any(named: 'opId'),
                    effectiveDate: today.wire,
                    weekdays: captureAny(named: 'weekdays'),
                    endsOn: any(named: 'endsOn'),
                    mode: any(named: 'mode'),
                  ),
                ).captured.single
                as List<RuleWeekday>;

        expect(
          weekdays
              .expand((day) => day.items)
              .map((item) => item.reading?.startDate),
          everyElement(datedRule.startsOn),
        );
      },
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an edit of a rule that starts later cannot start before it',
      build: () => buildCubit(
        rule: GroupRule(
          id: datedRule.id,
          cohortId: datedRule.cohortId,
          cohortName: datedRule.cohortName,
          audiences: datedRule.audiences,
          mode: GroupRuleMode.add,
          startsOn: '2026-12-20',
          canEdit: true,
          reaches: 0,
          current: const GroupRuleVersion(
            effectiveDate: '2026-12-20',
            weekdays: [
              RuleWeekday(weekday: 0, items: [prime]),
            ],
          ),
        ),
      ),
      act: (cubit) => cubit.chooseStart(today),
      verify: (cubit) => expect(
        cubit.state.draft.startsOn,
        const CairoDay(year: 2026, month: 12, day: 20),
      ),
    );
  });
}
