import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const priest = CoreUserRole(
    isPriest: true,
    churchWide: {CoreServantPermission.view, CoreServantPermission.setRule},
    byCohortRef: {},
  );
  const own = ItemSource(kind: RuleSource.personal);
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
    source: own,
  );
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    core: false,
    source: own,
  );
  const bible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 3,
    core: true,
    source: own,
  );
  const reading = RuleItem(
    key: 'r_0000abcd',
    type: CoreItemType.count,
    target: 2,
    core: false,
    reading: ReadingSpec(
      book: 'ACT',
      fromChapter: 1,
      toChapter: 28,
      startDate: '2026-10-01',
    ),
    source: own,
  );
  const visit = RuleItem(
    key: 'c_0000abcd',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'زيارة',
    source: own,
  );
  const unknown = RuleItem(
    key: 'x_new_kind',
    type: CoreItemType.count,
    target: 4,
    core: false,
    source: own,
  );
  // As the Core sends them: offered items name no source.
  final offered = [
    for (final item in [prime, jesusPrayer, bible]) item.copyWith(source: null),
  ];
  // Saturday is empty, and the days differ in their order.
  List<RuleWeekday> weekOf(List<RuleItem> Function(int day) itemsOf) => [
    for (int day = 0; day < DateTime.daysPerWeek; day++)
      RuleWeekday(weekday: day, items: day == 6 ? const [] : itemsOf(day)),
  ];
  final days = weekOf(
    (day) => [
      if (day.isOdd) unknown,
      prime,
      jesusPrayer.copyWith(target: day == 5 ? 100 : 50),
      reading,
      visit,
      if (day.isEven) unknown,
    ],
  );
  const comingDate = CairoDay(year: 2027, month: 1, day: 10);
  final comingDays = weekOf((_) => [prime, bible]);

  RuleView ruleOf(
    List<RuleWeekday> weekdays, {
    CairoDay? upcomingFrom,
    List<RuleWeekday> upcoming = const [],
  }) => RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: offered,
    weekdays: weekdays,
    upcoming: upcomingFrom == null
        ? null
        : RuleView(
            source: RuleSource.personal,
            setByKind: 'account',
            effectiveDate: upcomingFrom.wire,
            offeredItems: const [],
            weekdays: upcoming,
          ),
  );

  final rule = ruleOf(days);
  final ruleWithComing = ruleOf(
    days,
    upcomingFrom: comingDate,
    upcoming: comingDays,
  );
  final noon = Clock.fixed(DateTime.utc(2026, 12, 22, 10));
  const tomorrow = CairoDay(year: 2026, month: 12, day: 23);

  late MockCoreSupervisionApi supervisionApi;

  List<Object?> bodyOf(List<RuleWeekday> days) => [
    for (final day in days) day.toWriteJson(),
  ];

  setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

  setUp(() => supervisionApi = MockCoreSupervisionApi());

  void answerRuleSaves(Future<RuleView> Function(Invocation call) answer) =>
      when(
        () => supervisionApi.setPersonRule(
          personRef: any(named: 'personRef'),
          opId: any(named: 'opId'),
          effectiveDate: any(named: 'effectiveDate'),
          weekdays: any(named: 'weekdays'),
        ),
      ).thenAnswer(answer);

  /// The weekdays of each save, as written.
  List<Object?> sentBodies() => [
    for (final sent in verify(
      () => supervisionApi.setPersonRule(
        personRef: any(named: 'personRef'),
        opId: any(named: 'opId'),
        effectiveDate: any(named: 'effectiveDate'),
        weekdays: captureAny(named: 'weekdays'),
      ),
    ).captured)
      bodyOf(sent as List<RuleWeekday>),
  ];

  ServantMemberRuleCubit build({CoreUserRole role = priest}) =>
      ServantMemberRuleCubit(
        personRef: 'person-1',
        cohort: classCohort,
        supervisionApi: supervisionApi,
        groupRulesApi: MockCoreGroupRulesApi(),
        role: role,
        featureFlags: FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
        ),
      );

  ServantMemberRuleLoaded loadedOf(ServantMemberRuleCubit cubit) =>
      cubit.state as ServantMemberRuleLoaded;

  ServantMemberRuleLoaded loaded(RuleView rule) => ServantMemberRuleLoaded(
    today: const CairoDay(year: 2026, month: 12, day: 22),
    rule: rule,
    canSetRule: true,
  );

  group("ServantMemberRuleCubit edits", () {
    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'items removed and put back are saved as read',
      build: () {
        answerRuleSaves((_) async => rule);

        return build();
      },
      seed: () => loaded(rule),
      act: (cubit) async {
        const weekdaysHeld = {
          CoreWeekday.sunday,
          CoreWeekday.monday,
          CoreWeekday.tuesday,
          CoreWeekday.wednesday,
          CoreWeekday.thursday,
          CoreWeekday.friday,
        };
        for (final item in [prime, jesusPrayer, reading, visit, unknown]) {
          cubit
            ..editItem(RemoveRuleItem(item))
            ..editItem(
              SetRuleItem(item.copyWith(source: null), weekdaysHeld),
            );
        }
        await withClock(noon, cubit.saveRule);
      },
      verify: (_) => expect(sentBodies(), [bodyOf(days)]),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a changed target alone is an unsaved change',
      build: build,
      seed: () => loaded(rule),
      act: (cubit) => cubit.editItem(
        const SetRuleItem(reading, {
          CoreWeekday.sunday,
          CoreWeekday.monday,
          CoreWeekday.tuesday,
          CoreWeekday.wednesday,
          CoreWeekday.thursday,
          CoreWeekday.friday,
        }, target: 3),
      ),
      verify: (cubit) => expect(loadedOf(cubit).hasUnsavedChanges, isTrue),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a second change for tomorrow is sent with the first one still in it',
      build: () {
        answerRuleSaves(
          (call) async => ruleOf(
            days,
            upcomingFrom: tomorrow,
            upcoming: call.namedArguments[#weekdays] as List<RuleWeekday>,
          ),
        );

        return build();
      },
      seed: () => loaded(rule),
      act: (cubit) => withClock(noon, () async {
        cubit
          ..editItem(const RemoveRuleItem(prime))
          ..chooseStart(tomorrow);
        await cubit.saveRule();
        cubit.editItem(const RemoveRuleItem(visit));
        await cubit.saveRule();
      }),
      verify: (_) => expect(
        sentBodies().last,
        bodyOf([
          for (final day in days)
            RuleWeekday(
              weekday: day.weekday,
              items: [
                for (final item in day.items)
                  if (item.key != prime.key && item.key != visit.key) item,
              ],
            ),
        ]),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'after a save for tomorrow the day stays and nothing is left unsaved',
      build: () {
        answerRuleSaves(
          (call) async => ruleOf(
            days,
            upcomingFrom: tomorrow,
            upcoming: call.namedArguments[#weekdays] as List<RuleWeekday>,
          ),
        );

        return build();
      },
      seed: () => loaded(rule),
      act: (cubit) => withClock(noon, () {
        cubit
          ..editItem(const RemoveRuleItem(prime))
          ..chooseStart(tomorrow);

        return cubit.saveRule();
      }),
      verify: (cubit) => expect(
        (
          loadedOf(cubit).changes.firstDayFrom(
            const CairoDay(year: 2026, month: 12, day: 22),
          ),
          loadedOf(cubit).hasUnsavedChanges,
        ),
        (tomorrow, false),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a change from the day the coming rule starts is built on it',
      build: () {
        answerRuleSaves((_) async => rule);

        return build();
      },
      seed: () => loaded(ruleWithComing),
      act: (cubit) => withClock(noon, () {
        cubit
          ..editItem(const RemoveRuleItem(prime))
          ..chooseStart(comingDate);

        return cubit.saveRule();
      }),
      verify: (_) => expect(sentBodies(), [
        bodyOf(weekOf((_) => [bible])),
      ]),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      "a change from a day before the coming rule is built on today's",
      build: () {
        answerRuleSaves((_) async => rule);

        return build();
      },
      seed: () => loaded(ruleWithComing),
      act: (cubit) => withClock(noon, () {
        cubit.chooseStart(tomorrow);

        return cubit.saveRule();
      }),
      verify: (_) => expect(sentBodies(), [bodyOf(days)]),
    );
  });
}
