import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/repos/feature_flags_repository.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_rules_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_rules_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_rules.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_status.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

void main() {
  final groupRulesOn = FakeFeatureFlagsRepo(
    enableSpiritualNotebookGroupRules: true,
  );
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  const today = CairoDay(year: 2026, month: 12, day: 10);

  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    parentRef: 'svc:service-1',
    deleted: false,
    canSetRule: true,
  );
  const servantsCohort = CoreCohort(
    id: 'servants-service-1',
    ref: 'svc:service-1:servants',
    name: 'خدام ابتدائي',
    kind: CoreCohortKind.servants,
    parentRef: 'svc:service-1',
    deleted: false,
    canSetRule: true,
  );
  const version = GroupRuleVersion(effectiveDate: '2026-12-01', weekdays: []);
  const activeRule = GroupRule(
    id: 'rule-1',
    cohortId: 'cohort-1',
    cohortName: 'فصل رابعة',
    audiences: [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: '2026-12-01',
    canEdit: true,
    reaches: 28,
    current: version,
  );
  const upcomingRule = GroupRule(
    id: 'rule-2',
    cohortId: 'cohort-1',
    cohortName: 'فصل رابعة',
    audiences: [GroupAudience.members],
    mode: GroupRuleMode.replace,
    startsOn: '2026-12-20',
    canEdit: true,
    reaches: 28,
    current: version,
  );
  const endedRule = GroupRule(
    id: 'rule-3',
    cohortId: 'cohort-1',
    cohortName: 'فصل رابعة',
    audiences: [GroupAudience.members],
    mode: GroupRuleMode.add,
    startsOn: '2026-11-01',
    endsOn: '2026-11-30',
    canEdit: true,
    reaches: 0,
    current: version,
  );
  const loaded = CohortRulesLoaded(
    rules: [activeRule, upcomingRule],
    offered: [],
    today: today,
    canSetRule: true,
  );
  const offline = CoreNetworkException(message: 'offline');

  late MockCoreGroupRulesApi groupRulesApi;

  CohortRulesCubit buildCubit({
    CoreCohort cohort = classCohort,
    FeatureFlagsRepository? featureFlags,
  }) => CohortRulesCubit(
    cohort: cohort,
    groupRulesApi: groupRulesApi,
    featureFlags: featureFlags ?? groupRulesOn,
  );

  void answerEnd(Future<GroupRule> Function() answer) => when(
    () => groupRulesApi.endCohortRule(
      cohortId: any(named: 'cohortId'),
      ruleId: any(named: 'ruleId'),
      opId: any(named: 'opId'),
      endsOn: any(named: 'endsOn'),
    ),
  ).thenAnswer((_) => answer());

  setUp(() {
    groupRulesApi = MockCoreGroupRulesApi();
    when(
      () => groupRulesApi.getCohortRules(classCohort.id),
    ).thenAnswer(
      (_) async =>
          const CohortRules(rules: [activeRule, upcomingRule], offered: []),
    );
    when(
      () => groupRulesApi.getCohortRules(classCohort.id, includeEnded: true),
    ).thenAnswer(
      (_) async => const CohortRules(
        rules: [activeRule, upcomingRule, endedRule],
        offered: [],
      ),
    );
  });

  group('CohortRulesCubit', () {
    blocTest<CohortRulesCubit, CohortRulesState>(
      'sorts the rules into running now, coming and ended by the Cairo day',
      build: buildCubit,
      act: (cubit) => withClock(noon, cubit.load),
      verify: (cubit) => expect(
        [
          for (final status in GroupRuleStatus.values)
            (cubit.state as CohortRulesLoaded).rulesWith(status),
        ],
        [
          [activeRule],
          [upcomingRule],
          <GroupRule>[],
        ],
      ),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'a servant with set_rule on the class may add a rule',
      build: buildCubit,
      act: (cubit) => withClock(noon, cubit.load),
      verify: (cubit) => expect(cubit.state, loaded),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      "on a servants cohort set_rule is not enough: only the servants' rule "
      'setter may add a rule',
      build: () {
        when(
          () => groupRulesApi.getCohortRules(servantsCohort.id),
        ).thenAnswer((_) async => const CohortRules(rules: [], offered: []));

        return buildCubit(cohort: servantsCohort);
      },
      act: (cubit) => withClock(noon, cubit.load),
      verify: (cubit) => expect(
        cubit.state,
        isA<CohortRulesLoaded>().having(
          (loaded) => loaded.canSetRule,
          'canSetRule',
          isFalse,
        ),
      ),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'while group rules are off nothing is asked of the Core',
      build: () => buildCubit(featureFlags: FakeFeatureFlagsRepo()),
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state, const CohortRulesFeatureDisabled());
        verifyNever(
          () => groupRulesApi.getCohortRules(
            any(),
            includeEnded: any(named: 'includeEnded'),
          ),
        );
      },
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'a Core that answers feature_disabled says the feature is not there yet',
      build: () {
        when(
          () => groupRulesApi.getCohortRules(classCohort.id),
        ).thenThrow(const CoreFeatureDisabledException(message: ''));

        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(cubit.state, const CohortRulesFeatureDisabled()),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'rules that cannot be read say why',
      build: () {
        when(
          () => groupRulesApi.getCohortRules(classCohort.id),
        ).thenThrow(offline);

        return buildCubit();
      },
      act: (cubit) => cubit.load(),
      verify: (cubit) =>
          expect(cubit.state, const CohortRulesLoadFailed(offline)),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'opening «خلص» reads the ended rules too',
      build: buildCubit,
      seed: () => loaded,
      act: (cubit) => withClock(noon, cubit.loadEnded),
      verify: (cubit) => expect(
        (cubit.state as CohortRulesLoaded).rulesWith(GroupRuleStatus.ended),
        [endedRule],
      ),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'ended rules that cannot be read leave the list as it was and say why',
      build: () {
        when(
          () => groupRulesApi.getCohortRules(
            classCohort.id,
            includeEnded: true,
          ),
        ).thenThrow(offline);

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) => cubit.loadEnded(),
      verify: (cubit) => expect(
        cubit.state,
        CohortRulesEndedLoadFailed.from(loaded, offline),
      ),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'a reload after «خلص» was opened keeps the ended rules',
      build: buildCubit,
      seed: () => loaded.copyWith(
        rules: const [activeRule, upcomingRule, endedRule],
        hasEnded: true,
      ),
      act: (cubit) => withClock(noon, cubit.load),
      verify: (cubit) => expect(
        (cubit.state as CohortRulesLoaded).rulesWith(GroupRuleStatus.ended),
        [endedRule],
      ),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'an ended rule shows its new last day',
      build: () {
        answerEnd(
          () async => const GroupRule(
            id: 'rule-1',
            cohortId: 'cohort-1',
            cohortName: 'فصل رابعة',
            audiences: [GroupAudience.members],
            mode: GroupRuleMode.add,
            startsOn: '2026-12-01',
            endsOn: '2026-12-10',
            canEdit: true,
            reaches: 28,
            current: version,
          ),
        );

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) => cubit.endRule(activeRule, today),
      verify: (cubit) => expect(
        cubit.state,
        isA<CohortRuleEnded>().having(
          (ended) => ended.rules.first.endsOn,
          'endsOn',
          today.wire,
        ),
      ),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'an end the Core refuses as off says so and leaves the rule running',
      build: () {
        answerEnd(
          () => Future.error(const CoreFeatureDisabledException(message: '')),
        );

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) => cubit.endRule(activeRule, today),
      verify: (cubit) => expect(
        cubit.state,
        CohortRuleEndFailed.from(
          loaded,
          const CoreFeatureDisabledException(message: ''),
        ),
      ),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'ending again after a lost answer sends the same op_id',
      build: () {
        answerEnd(() => Future.error(offline));

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) async {
        await cubit.endRule(activeRule, today);
        await cubit.endRule(activeRule, today);
      },
      verify: (_) {
        final opIds = verify(
          () => groupRulesApi.endCohortRule(
            cohortId: classCohort.id,
            ruleId: activeRule.id,
            opId: captureAny(named: 'opId'),
            endsOn: today.wire,
          ),
        ).captured;
        expect(opIds.toSet(), hasLength(1));
      },
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'ending on another day is a new action with its own op_id',
      build: () {
        answerEnd(() => Future.error(offline));

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) async {
        await cubit.endRule(activeRule, today);
        await cubit.endRule(activeRule, today.plusDays(3));
      },
      verify: (_) {
        final opIds = verify(
          () => groupRulesApi.endCohortRule(
            cohortId: classCohort.id,
            ruleId: activeRule.id,
            opId: captureAny(named: 'opId'),
            endsOn: any(named: 'endsOn'),
          ),
        ).captured;
        expect(opIds.toSet(), hasLength(2));
      },
    );
  });
}
