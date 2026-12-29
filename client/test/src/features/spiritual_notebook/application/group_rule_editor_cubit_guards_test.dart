import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/group_rule_editor_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/ends_on_change.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

/// What must not change what a servant has written, or send what he did not.
void main() {
  const today = CairoDay(year: 2026, month: 12, day: 10);
  const tomorrow = CairoDay(year: 2026, month: 12, day: 11);
  const service = CoreCohort(
    id: 'service-1',
    ref: 'svc:service-1',
    name: 'ابتدائي',
    kind: CoreCohortKind.service,
    deleted: false,
    canSetRule: true,
    canSetServantsRule: true,
  );
  CoreCohort cohortOf(CoreCohortKind kind, {bool canSetServantsRule = true}) =>
      CoreCohort(
        id: 'service-1',
        ref: 'svc:service-1',
        name: 'ابتدائي',
        kind: kind,
        deleted: false,
        canSetRule: true,
        canSetServantsRule: canSetServantsRule,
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
    type: CoreItemType.check,
    target: 1,
  );
  GroupRule ruleOfKind(GroupRuleMode mode) => GroupRule(
    id: 'rule-1',
    cohortId: 'service-1',
    cohortName: 'ابتدائي',
    audiences: const [GroupAudience.members],
    mode: mode,
    startsOn: '2026-12-01',
    canEdit: true,
    reaches: 28,
    current: const GroupRuleVersion(
      effectiveDate: '2026-12-01',
      weekdays: [
        RuleWeekday(weekday: 0, items: [bible]),
      ],
    ),
  );
  final savedRule = ruleOfKind(GroupRuleMode.add);
  const offline = CoreNetworkException(message: 'offline');

  late MockCoreGroupRulesApi groupRulesApi;
  late DateTime now;

  /// A save that the clock of the test reaches: 12:00 Cairo on the 10th.
  Future<T> onClock<T>(Future<T> Function() act) =>
      withClock(Clock(() => now), act);

  GroupRuleEditorCubit buildCubit({
    CoreCohort cohort = service,
    GroupRule? rule,
  }) => withClock(
    Clock(() => now),
    () => GroupRuleEditorCubit(
      cohort: cohort,
      rule: rule,
      offered: const [bible, prime],
      groupRulesApi: groupRulesApi,
    ),
  );

  GroupRuleEditorCubit withAnItem({GroupRule? rule}) =>
      buildCubit(rule: rule)..addItem(praying);

  RuleWeek weekOf(GroupRuleEditorCubit cubit) => cubit.state.draft.week;

  setUpAll(() {
    registerFallbackValue(GroupRuleMode.add);
    registerFallbackValue(const KeepEndsOn());
  });

  setUp(() {
    groupRulesApi = MockCoreGroupRulesApi();
    now = DateTime.utc(2026, 12, 10, 10);
  });

  group('GroupRuleEditorCubit, another content', () {
    final changes = <String, void Function(GroupRuleEditorCubit)>{
      'audience': (cubit) => cubit.toggleAudience(GroupAudience.servants),
      'item': (cubit) => cubit.addItem(praying),
    };
    for (final MapEntry(key: what, value: change) in changes.entries) {
      late List<Object?> opIds;

      blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
        'another $what after a lost answer is sent under a new op_id',
        build: () {
          opIds = [];
          when(
            () => groupRulesApi.createCohortRule(
              cohortId: any(named: 'cohortId'),
              opId: any(named: 'opId'),
              audiences: any(named: 'audiences'),
              mode: any(named: 'mode'),
              startsOn: any(named: 'startsOn'),
              weekdays: any(named: 'weekdays'),
              endsOn: any(named: 'endsOn'),
            ),
          ).thenAnswer((invocation) async {
            opIds.add(invocation.namedArguments[#opId]);
            throw offline;
          });

          return withAnItem();
        },
        act: (cubit) => onClock(() async {
          await cubit.save();
          change(cubit);
          await cubit.save();
        }),
        verify: (_) => expect(opIds.toSet(), hasLength(2)),
      );
    }
  });

  group('GroupRuleEditorCubit, an edit', () {
    late Object? sentFrom;
    late List<Object?> opIds;

    // Its week holds the program's items already: only the kind differs.
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'another kind after a lost answer is sent under a new op_id',
      build: () {
        opIds = [];
        when(
          () => groupRulesApi.editCohortRule(
            cohortId: any(named: 'cohortId'),
            ruleId: any(named: 'ruleId'),
            opId: any(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
            endsOn: any(named: 'endsOn'),
            mode: any(named: 'mode'),
          ),
        ).thenAnswer((invocation) async {
          opIds.add(invocation.namedArguments[#opId]);
          throw offline;
        });
        final cubit = buildCubit(rule: savedRule);
        for (final item in [bible, prime]) {
          cubit.editItem(SetRuleItem(item, WeekdaySet.everyDay.days));
        }

        return cubit;
      },
      act: (cubit) => onClock(() async {
        await cubit.save();
        cubit.chooseMode(GroupRuleMode.replace);
        await cubit.save();
      }),
      verify: (_) => expect(opIds.toSet(), hasLength(2)),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'goes out from the day he chose',
      build: () {
        when(
          () => groupRulesApi.editCohortRule(
            cohortId: any(named: 'cohortId'),
            ruleId: any(named: 'ruleId'),
            opId: any(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
            endsOn: any(named: 'endsOn'),
            mode: any(named: 'mode'),
          ),
        ).thenAnswer((invocation) async {
          sentFrom = invocation.namedArguments[#effectiveDate];

          return savedRule;
        });

        return buildCubit(rule: savedRule);
      },
      act: (cubit) => onClock(() async {
        cubit.chooseStart(const CairoDay(year: 2026, month: 12, day: 20));
        await cubit.save();
      }),
      verify: (_) => expect(sentFrom, '2026-12-20'),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'that is a full rule already does not say again that it becomes one',
      build: () => buildCubit(
        rule: ruleOfKind(GroupRuleMode.replace),
      ),
      verify: (cubit) => expect(
        (cubit.state.draft as EditedGroupRuleDraft).becomesFullRule,
        isFalse,
      ),
    );
  });

  group('GroupRuleEditorCubit, what a choice leaves', () {
    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'the kind already chosen, tapped again, changes nothing',
      build: buildCubit,
      act: (cubit) {
        cubit
          ..chooseMode(GroupRuleMode.replace)
          ..editItem(const RemoveRuleItem(prime))
          ..chooseMode(GroupRuleMode.replace);
      },
      verify: (cubit) => expect(weekOf(cubit).itemWith(prime.key), isNull),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an item already in the rule, added again, keeps its days',
      build: buildCubit,
      act: (cubit) {
        cubit
          ..editItem(const SetRuleItem(bible, {CoreWeekday.tuesday}))
          ..addItem(const NewProgramItem(bible));
      },
      verify: (cubit) => expect(weekOf(cubit).itemWith(bible.key)?.days, {
        CoreWeekday.tuesday,
      }),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a new rule turned full still lists what he added',
      build: withAnItem,
      act: (cubit) => cubit.chooseMode(GroupRuleMode.replace),
      verify: (cubit) => expect(
        cubit.state.draft.listedItems.map((item) => item.title),
        contains(praying.title),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'an edit turned into added items still lists what he took out',
      build: () => buildCubit(
        rule: ruleOfKind(GroupRuleMode.replace),
      ),
      act: (cubit) {
        cubit.addItem(praying);
        cubit
          ..editItem(RemoveRuleItem(cubit.state.draft.listedItems.last))
          ..chooseMode(GroupRuleMode.add);
      },
      verify: (cubit) => expect(
        cubit.state.draft.listedItems.map((item) => item.title),
        contains(praying.title),
      ),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a full rule takes what the program marks core as core',
      build: buildCubit,
      act: (cubit) {
        cubit
          ..addItem(
            const NewProgramItem(
              RuleItem(
                key: 'bible',
                type: CoreItemType.count,
                target: 3,
                core: false,
              ),
            ),
          )
          ..chooseMode(GroupRuleMode.replace);
      },
      verify: (cubit) => expect(cubit.state.draft.problem, isNull),
    );

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'a rule may end on the day it starts',
      build: withAnItem,
      act: (cubit) => cubit.chooseEnd(today),
      verify: (cubit) => expect(cubit.state.draft.problem, isNull),
    );

    final unsaved = <String, void Function(GroupRuleEditorCubit)>{
      'first day': (cubit) => cubit.chooseStart(tomorrow),
      'last day': (cubit) => cubit.chooseEnd(tomorrow),
      'audience': (cubit) => cubit.toggleAudience(GroupAudience.servants),
    };
    for (final MapEntry(key: what, value: change) in unsaved.entries) {
      blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
        'another $what is an unsaved change',
        build: buildCubit,
        act: change,
        verify: (cubit) => expect(cubit.state.hasUnsavedChanges, isTrue),
      );
    }

    blocTest<GroupRuleEditorCubit, GroupRuleEditorState>(
      'on a service without the right to its servants, choosing them changes '
      'nothing',
      build: () => buildCubit(
        cohort: cohortOf(
          CoreCohortKind.service,
          canSetServantsRule: false,
        ),
      ),
      act: (cubit) => cubit.toggleAudience(GroupAudience.servants),
      verify: (cubit) =>
          expect(cubit.state.draft.audiences, [GroupAudience.members]),
    );
  });
}
