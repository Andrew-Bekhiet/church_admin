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
  final followUpOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookSupervision: true,
  );

  group('ServantMemberRuleCubit', () {
    late MockCoreSupervisionApi supervisionApi;
    late MockCoreGroupRulesApi groupRulesApi;

    const classCohort = CoreCohort(
      id: 'cohort-1',
      ref: 'cls:class-1',
      name: 'فصل رابعة',
      kind: CoreCohortKind.classCohort,
      parentRef: 'svc:service-1',
      deleted: false,
    );
    const servantsCohort = CoreCohort(
      id: 'servants-1',
      ref: 'svc:service-1:servants',
      name: 'خدام ابتدائي',
      kind: CoreCohortKind.servants,
      parentRef: 'svc:service-1',
      deleted: false,
    );
    const ruleSetter = CoreUserRole(
      isPriest: false,
      churchWide: {},
      byCohortRef: {
        'svc:service-1': {
          CoreServantPermission.view,
          CoreServantPermission.setRule,
        },
      },
    );
    const viewer = CoreUserRole(
      isPriest: false,
      churchWide: {},
      byCohortRef: {
        'svc:service-1': {CoreServantPermission.view},
      },
    );
    const prayer = RuleItem(
      key: 'prayer_prime',
      type: CoreItemType.check,
      target: 1,
      core: true,
    );
    const programRule = RuleView(
      source: RuleSource.program,
      setByKind: 'program',
      weekdays: [
        RuleWeekday(weekday: 0, items: [prayer]),
      ],
      offeredItems: [prayer],
    );
    const today = CairoDay(year: 2026, month: 12, day: 22);
    final readOn = Clock.fixed(DateTime.utc(2026, 12, 22, 10));
    const loaded = ServantMemberRuleLoaded(
      today: today,
      rule: programRule,
      canSetRule: true,
    );
    const offline = CoreNetworkException(message: 'offline');

    setUpAll(() => registerFallbackValue(<RuleWeekday>[]));

    setUp(() {
      supervisionApi = MockCoreSupervisionApi();
      groupRulesApi = MockCoreGroupRulesApi();
      when(
        () => supervisionApi.getPersonRule('person-1'),
      ).thenAnswer((_) async => programRule);
    });

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a servant with set_rule on the class may change the rule and the level',
      build: () => ServantMemberRuleCubit(
        supervisionApi: supervisionApi,
        groupRulesApi: groupRulesApi,
        featureFlags: followUpOn,
        personRef: 'person-1',
        role: ruleSetter,
        cohort: classCohort,
      ),
      act: (cubit) => withClock(readOn, cubit.loadRule),
      verify: (cubit) => expect(cubit.state, loaded),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a servant without set_rule only reads the rule',
      build: () => ServantMemberRuleCubit(
        supervisionApi: supervisionApi,
        groupRulesApi: groupRulesApi,
        featureFlags: followUpOn,
        personRef: 'person-1',
        role: viewer,
        cohort: classCohort,
      ),
      act: (cubit) => withClock(readOn, cubit.loadRule),
      verify: (cubit) => expect(
        cubit.state,
        const ServantMemberRuleLoaded(
          today: today,
          rule: programRule,
          canSetRule: false,
        ),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'on a servants cohort set_rule on the service is not enough: only the '
      "priest sets a servant's rule",
      build: () => ServantMemberRuleCubit(
        supervisionApi: supervisionApi,
        groupRulesApi: groupRulesApi,
        featureFlags: followUpOn,
        personRef: 'person-1',
        role: ruleSetter,
        cohort: servantsCohort,
      ),
      act: (cubit) => withClock(readOn, cubit.loadRule),
      verify: (cubit) => expect(
        cubit.state,
        const ServantMemberRuleLoaded(
          today: today,
          rule: programRule,
          canSetRule: false,
        ),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a rule that cannot be read says why',
      build: () {
        when(
          () => supervisionApi.getPersonRule('person-1'),
        ).thenThrow(offline);

        return ServantMemberRuleCubit(
          supervisionApi: supervisionApi,
          groupRulesApi: groupRulesApi,
          featureFlags: followUpOn,
          personRef: 'person-1',
          role: ruleSetter,
          cohort: classCohort,
        );
      },
      act: (cubit) => cubit.loadRule(),
      verify: (cubit) =>
          expect(cubit.state, const ServantMemberRuleLoadFailed(offline)),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a saved rule replaces the shown one, sent from the chosen Cairo day',
      build: () {
        const personalRule = RuleView(
          source: RuleSource.personal,
          setByKind: 'account',
          setByName: 'أستاذ مينا',
          effectiveDate: '2026-12-08',
          weekdays: [],
          offeredItems: [prayer],
        );
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: '2026-12-08',
            weekdays: any(named: 'weekdays'),
          ),
        ).thenAnswer((_) async => personalRule);

        return ServantMemberRuleCubit(
          supervisionApi: supervisionApi,
          groupRulesApi: groupRulesApi,
          featureFlags: followUpOn,
          personRef: 'person-1',
          role: ruleSetter,
          cohort: classCohort,
        );
      },
      seed: () => loaded,
      act: (cubit) => withClock(
        Clock.fixed(DateTime.utc(2026, 12, 1, 10)),
        () {
          cubit.chooseStart(const CairoDay(year: 2026, month: 12, day: 8));

          return cubit.saveRule();
        },
      ),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantMemberRuleSaved>().having(
          (saved) => saved.rule.source,
          'source',
          RuleSource.personal,
        ),
      ),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      'a 403 on saving takes the editing away',
      build: () {
        when(
          () => supervisionApi.setPersonRule(
            personRef: 'person-1',
            opId: any(named: 'opId'),
            effectiveDate: any(named: 'effectiveDate'),
            weekdays: any(named: 'weekdays'),
          ),
        ).thenThrow(const CoreForbiddenException(message: ''));

        return ServantMemberRuleCubit(
          supervisionApi: supervisionApi,
          groupRulesApi: groupRulesApi,
          featureFlags: followUpOn,
          personRef: 'person-1',
          role: ruleSetter,
          cohort: classCohort,
        );
      },
      seed: () => loaded,
      act: (cubit) => cubit.saveRule(),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantMemberRuleSaveFailed>().having(
          (failed) => failed.canSetRule,
          'canSetRule',
          isFalse,
        ),
      ),
    );
  });
}
