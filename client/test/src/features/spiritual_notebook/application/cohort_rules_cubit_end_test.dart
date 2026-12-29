import 'dart:async';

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

  group('CohortRulesCubit, an end the Core refuses', () {
    blocTest<CohortRulesCubit, CohortRulesState>(
      'a refused end reads the list again',
      build: () {
        answerEnd(
          () => Future.error(
            const CoreValidationException(fields: [], message: ''),
          ),
        );
        when(
          () => groupRulesApi.getCohortRules(classCohort.id),
        ).thenAnswer(
          (_) async => const CohortRules(rules: [upcomingRule], offered: []),
        );

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) => withClock(
        Clock.fixed(DateTime.utc(2026, 12, 11, 10)),
        () => cubit.endRule(activeRule, today),
      ),
      verify: (cubit) => expect(
        cubit.state,
        const CohortRulesLoaded(
          rules: [upcomingRule],
          offered: [],
          today: CairoDay(year: 2026, month: 12, day: 11),
          canSetRule: true,
        ),
      ),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'a refused end keeps the ended rules that were read',
      build: () {
        answerEnd(
          () => Future.error(
            const CoreValidationException(fields: [], message: ''),
          ),
        );

        return buildCubit();
      },
      seed: () => const CohortRulesLoaded(
        rules: [activeRule, upcomingRule, endedRule],
        offered: [],
        today: today,
        canSetRule: true,
        hasEnded: true,
      ),
      act: (cubit) => cubit.endRule(activeRule, today),
      verify: (cubit) => expect(
        (cubit.state as CohortRulesLoaded).rules,
        contains(endedRule),
      ),
    );

    blocTest<CohortRulesCubit, CohortRulesState>(
      'a list that cannot be read again after a refused end stays',
      build: () {
        const refused = CoreValidationException(fields: [], message: '');
        answerEnd(() => Future.error(refused));
        when(
          () => groupRulesApi.getCohortRules(classCohort.id),
        ).thenThrow(offline);

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) => cubit.endRule(activeRule, today),
      verify: (cubit) => expect(
        cubit.state,
        isA<CohortRuleEndFailed>().having(
          (failed) => failed.rules,
          'rules',
          loaded.rules,
        ),
      ),
    );

    late Completer<CohortRules> older;

    blocTest<CohortRulesCubit, CohortRulesState>(
      'a list read again late does not undo a newer read',
      build: () {
        answerEnd(
          () => Future.error(
            const CoreValidationException(fields: [], message: ''),
          ),
        );
        older = Completer();
        final reads = [
          older.future,
          Future.value(const CohortRules(rules: [upcomingRule], offered: [])),
        ];
        when(
          () => groupRulesApi.getCohortRules(classCohort.id),
        ).thenAnswer((_) => reads.removeAt(0));

        return buildCubit();
      },
      seed: () => loaded,
      act: (cubit) async {
        final ending = cubit.endRule(activeRule, today);
        await untilCalled(
          () => groupRulesApi.getCohortRules(classCohort.id),
        );
        await cubit.load();
        older.complete(const CohortRules(rules: [], offered: []));
        await ending;
      },
      verify: (cubit) => expect(
        (cubit.state as CohortRulesLoaded).rules,
        [upcomingRule],
      ),
    );
  });
}
