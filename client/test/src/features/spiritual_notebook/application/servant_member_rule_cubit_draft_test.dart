import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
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
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const jesusPrayer = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    core: false,
  );
  final rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: const [prime, jesusPrayer],
    weekdays: [
      for (int day = 0; day < DateTime.daysPerWeek; day++)
        RuleWeekday(
          weekday: day,
          items: [
            prime,
            jesusPrayer.copyWith(
              target: day == 5 ? 100 : 50,
              ownTarget: day == 0 ? 30 : null,
            ),
          ],
        ),
    ],
  );
  final loaded = ServantMemberRuleLoaded(
    today: const CairoDay(year: 2026, month: 12, day: 22),
    rule: rule,
    canSetRule: true,
  );
  final noon = Clock.fixed(DateTime.utc(2026, 12, 22, 10));
  const today = CairoDay(year: 2026, month: 12, day: 22);
  const tomorrow = CairoDay(year: 2026, month: 12, day: 23);

  const offline = CoreNetworkException(message: 'offline');

  late MockCoreSupervisionApi supervisionApi;
  late MockCoreGroupRulesApi groupRulesApi;

  setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    groupRulesApi = MockCoreGroupRulesApi();
  });

  void answerRuleSaves(Future<RuleView> Function() answer) => when(
    () => supervisionApi.setPersonRule(
      personRef: any(named: 'personRef'),
      opId: any(named: 'opId'),
      effectiveDate: any(named: 'effectiveDate'),
      weekdays: any(named: 'weekdays'),
    ),
  ).thenAnswer((_) => answer());

  List<Object?> sent({required Symbol argument}) => verify(
    () => supervisionApi.setPersonRule(
      personRef: 'person-1',
      opId: argument == #opId ? captureAny(named: 'opId') : any(named: 'opId'),
      effectiveDate: argument == #effectiveDate
          ? captureAny(named: 'effectiveDate')
          : any(named: 'effectiveDate'),
      weekdays: argument == #weekdays
          ? captureAny(named: 'weekdays')
          : any(named: 'weekdays'),
    ),
  ).captured;

  ServantMemberRuleCubit build() => ServantMemberRuleCubit(
    personRef: 'person-1',
    cohort: classCohort,
    supervisionApi: supervisionApi,
    groupRulesApi: groupRulesApi,
    role: priest,
    featureFlags: FakeFeatureFlagsRepo(
      enableSpiritualNotebookSupervision: true,
    ),
  );

  ServantMemberRuleLoaded loadedOf(ServantMemberRuleCubit cubit) =>
      cubit.state as ServantMemberRuleLoaded;

  group('ServantMemberRuleCubit draft', () {
    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a rule just read has no unsaved change',
      build: () {
        when(
          () => supervisionApi.getPersonRule('person-1'),
        ).thenAnswer((_) async => rule);

        return build();
      },
      act: (cubit) => cubit.loadRule(),
      verify: (cubit) => expect(loadedOf(cubit).hasUnsavedChanges, isFalse),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'an item taken off some days is an unsaved change on those days alone',
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.editItem(
        const SetRuleItem(prime, {CoreWeekday.sunday, CoreWeekday.monday}),
      ),
      verify: (cubit) => expect(
        [
          loadedOf(cubit).hasUnsavedChanges,
          loadedOf(cubit).draft.itemWith(prime.key)?.days,
        ],
        [
          true,
          {CoreWeekday.sunday, CoreWeekday.monday},
        ],
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a program item taken off every day is offered to be added again',
      build: build,
      seed: () => loaded,
      act: (cubit) => cubit.editItem(const RemoveRuleItem(prime)),
      verify: (cubit) =>
          expect(loadedOf(cubit).programItemsToAdd, const [prime]),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'saving sends each day of what nobody edited as it was read',
      build: () {
        answerRuleSaves(() async => rule);

        return build();
      },
      seed: () => loaded,
      act: (cubit) async {
        cubit.editItem(
          const SetRuleItem(prime, {CoreWeekday.sunday, CoreWeekday.monday}),
        );
        await withClock(noon, cubit.saveRule);
      },
      verify: (_) {
        final days = sent(argument: #weekdays).single! as List<RuleWeekday>;
        expect(
          [
            for (final day in days)
              [
                for (final item in day.items)
                  if (item.key == jesusPrayer.key) item.target,
              ],
          ],
          [
            [30],
            [50],
            [50],
            [50],
            [50],
            [100],
            [50],
          ],
        );
      },
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a rule saved at night starts on the Cairo day, not the UTC one',
      build: () {
        answerRuleSaves(() async => rule);

        return build();
      },
      seed: () => loaded,
      act: (cubit) => withClock(
        Clock.fixed(DateTime.utc(2026, 11, 30, 22, 30)),
        cubit.saveRule,
      ),
      verify: (_) => expect(sent(argument: #effectiveDate), ['2026-12-01']),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a rule set to start tomorrow is sent from the next Cairo day',
      build: () {
        answerRuleSaves(() async => rule);

        return build();
      },
      seed: () => loaded,
      act: (cubit) => withClock(noon, () {
        cubit.chooseStart(tomorrow);

        return cubit.saveRule();
      }),
      verify: (_) => expect(sent(argument: #effectiveDate), [tomorrow.wire]),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a start picked yesterday and saved today is sent as today',
      build: () {
        answerRuleSaves(() async => rule);

        return build();
      },
      seed: () => loaded,
      act: (cubit) async {
        withClock(
          Clock.fixed(DateTime.utc(2026, 12, 20, 10)),
          () => cubit.chooseStart(
            const CairoDay(year: 2026, month: 12, day: 21),
          ),
        );
        await withClock(noon, cubit.saveRule);
      },
      verify: (_) => expect(sent(argument: #effectiveDate), [today.wire]),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'choosing today again is no unsaved change',
      build: build,
      seed: () => loaded,
      act: (cubit) => withClock(noon, () {
        cubit
          ..chooseStart(tomorrow)
          ..chooseStart(today);
      }),
      verify: (cubit) => expect(loadedOf(cubit).hasUnsavedChanges, isFalse),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'the draft cannot be changed while it is on its way',
      build: () {
        answerRuleSaves(() => Completer<RuleView>().future);

        return build();
      },
      seed: () => loaded,
      act: (cubit) => withClock(noon, () {
        unawaited(cubit.saveRule());
        cubit
          ..editItem(const RemoveRuleItem(prime))
          ..chooseStart(tomorrow);
      }),
      verify: (cubit) => expect(loadedOf(cubit).hasUnsavedChanges, isFalse),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'the next edit takes the failure away',
      build: () {
        answerRuleSaves(() async => throw offline);

        return build();
      },
      seed: () => loaded,
      act: (cubit) => withClock(noon, () async {
        await cubit.saveRule();
        cubit.editItem(const RemoveRuleItem(prime));
      }),
      verify: (cubit) => expect(loadedOf(cubit).ruleSaveError, isNull),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'the next try takes the failure away while it is on its way',
      build: () {
        final refusal = Future<RuleView>.error(offline)..ignore();
        final answers = [
          refusal,
          Completer<RuleView>().future,
        ];
        answerRuleSaves(() => answers.removeAt(0));

        return build();
      },
      seed: () => loaded,
      act: (cubit) => withClock(noon, () async {
        await cubit.saveRule();
        unawaited(cubit.saveRule());
      }),
      verify: (cubit) => expect(loadedOf(cubit).ruleSaveError, isNull),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'choosing another first day takes the failure away',
      build: () {
        answerRuleSaves(() async => throw offline);

        return build();
      },
      seed: () => loaded,
      act: (cubit) => withClock(noon, () async {
        await cubit.saveRule();
        cubit.chooseStart(tomorrow);
      }),
      verify: (cubit) => expect(loadedOf(cubit).ruleSaveError, isNull),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'without the right to set the rule nothing changes the draft',
      build: build,
      seed: () => ServantMemberRuleLoaded(
        today: const CairoDay(year: 2026, month: 12, day: 22),
        rule: rule,
        canSetRule: false,
      ),
      act: (cubit) => withClock(noon, () {
        cubit
          ..editItem(const RemoveRuleItem(prime))
          ..chooseStart(tomorrow);
      }),
      expect: () => const <ServantMemberRuleState>[],
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'an edit that comes after the screen is left is dropped',
      build: build,
      seed: () => loaded,
      act: (cubit) async {
        await cubit.close();
        cubit.editItem(const RemoveRuleItem(prime));
      },
      expect: () => const <ServantMemberRuleState>[],
      errors: () => isEmpty,
    );
  });
}
