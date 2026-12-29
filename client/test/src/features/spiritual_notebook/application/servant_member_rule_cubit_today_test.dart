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
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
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
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  const bible = RuleItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 3,
    core: true,
  );
  // A rule with bible takes over on 23 December.
  const rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'account',
    offeredItems: [prime, bible],
    weekdays: [
      RuleWeekday(weekday: 0, items: [prime]),
    ],
    upcoming: RuleView(
      source: RuleSource.personal,
      setByKind: 'account',
      effectiveDate: '2026-12-23',
      offeredItems: [],
      weekdays: [
        RuleWeekday(weekday: 0, items: [bible]),
      ],
    ),
  );
  final readOn = Clock.fixed(DateTime.utc(2026, 12, 22, 10));
  final twoDaysOn = Clock.fixed(DateTime.utc(2026, 12, 24, 10));

  late MockCoreSupervisionApi supervisionApi;

  setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    when(
      () => supervisionApi.getPersonRule('person-1'),
    ).thenAnswer((_) async => rule);
    when(
      () => supervisionApi.setPersonRule(
        personRef: any(named: 'personRef'),
        opId: any(named: 'opId'),
        effectiveDate: any(named: 'effectiveDate'),
        weekdays: any(named: 'weekdays'),
      ),
    ).thenThrow(const CoreNetworkException(message: 'offline'));
  });

  ServantMemberRuleCubit build() => ServantMemberRuleCubit(
    personRef: 'person-1',
    cohort: const CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      deleted: false,
    ),
    supervisionApi: supervisionApi,
    groupRulesApi: MockCoreGroupRulesApi(),
    role: const CoreUserRole(
      isPriest: true,
      churchWide: {CoreServantPermission.setRule},
      byCohortRef: {},
    ),
    featureFlags: FakeFeatureFlagsRepo(
      enableSpiritualNotebookSupervision: true,
    ),
  );

  ServantMemberRuleLoaded loadedOf(ServantMemberRuleCubit cubit) =>
      cubit.state as ServantMemberRuleLoaded;

  group('ServantMemberRuleCubit today', () {
    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a state shows the same draft whenever it is read',
      build: build,
      act: (cubit) => withClock(readOn, cubit.loadRule),
      verify: (cubit) => expect(
        withClock(twoDaysOn, () => loadedOf(cubit).draft.items.single.key),
        prime.key,
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'choosing a first day reads the day again',
      build: build,
      act: (cubit) async {
        await withClock(readOn, cubit.loadRule);
        withClock(
          twoDaysOn,
          () => cubit.chooseStart(
            const CairoDay(year: 2026, month: 12, day: 24),
          ),
        );
      },
      verify: (cubit) =>
          expect(loadedOf(cubit).draft.items.single.key, bible.key),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'saving reads the day again',
      build: build,
      act: (cubit) async {
        await withClock(readOn, cubit.loadRule);
        await withClock(twoDaysOn, cubit.saveRule);
      },
      verify: (cubit) {
        expect(loadedOf(cubit).draft.items.single.key, bible.key);
        expect(
          verify(
            () => supervisionApi.setPersonRule(
              personRef: 'person-1',
              opId: any(named: 'opId'),
              effectiveDate: captureAny(named: 'effectiveDate'),
              weekdays: captureAny(named: 'weekdays'),
            ),
          ).captured,
          [
            '2026-12-24',
            [
              const RuleWeekday(weekday: 0, items: [bible]),
              for (final day in [1, 2, 3, 4, 5, 6])
                RuleWeekday(weekday: day, items: const []),
            ],
          ],
        );
      },
    );
  });
}
