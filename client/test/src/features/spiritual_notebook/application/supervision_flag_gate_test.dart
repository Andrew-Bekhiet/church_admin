import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_class_figures_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_class_figures_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_leaderboard_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_leaderboard_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_http_client.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_supervision_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_config.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_user_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/medal_collection.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../fakes/fake_feature_flags_repo.dart';
import '../support/fake_core_server.dart';

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

/// Follow-up («المتابعة») is behind `spiritual_notebook_supervision`: while it
/// is off, no supervision call reaches the Core (split map §4's list).
void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const personRef = 'person-1';
  const summaryPath = '/v1/cohorts/cohort-1/summary';
  const personSummaryPath = '/v1/people/person-1/summary';
  const rulePath = '/v1/people/person-1/rule';
  const leaderboardPath = '/v1/leaderboard';
  final loadedCohort = ServantCohortLoaded(
    cohortId: classCohort.id,
    summary: CohortSummary(
      cohortId: classCohort.id,
      day: '2026-12-01',
      items: const [],
    ),
    directory: const {},
    filter: ServantCohortFilter.all,
  );
  const loadedMember = ServantMemberLoaded(
    summary: PersonSummary(
      personRef: personRef,
      linked: true,
      needsEncouragement: true,
    ),
    lastSevenDays: [],
    medals: MedalCollection(earned: [], locked: []),
  );
  final loadedRule = ServantMemberRuleLoaded(
    today: const CairoDay(year: 2026, month: 12, day: 22),
    rule: RuleView.fromJson(const {}),
    canSetRule: true,
  );
  const ruleSetter = CoreUserRole(
    isPriest: true,
    churchWide: {CoreServantPermission.setRule},
    byCohortRef: {},
  );

  late FakeCoreServer server;
  late CoreSupervisionApi supervisionApi;
  late CoreGroupRulesApi groupRulesApi;
  late MockPersonDirectoryResolver personResolver;
  late FakeFeatureFlagsRepo followUpOff;
  late FakeFeatureFlagsRepo followUpOn;

  setUpAll(() => registerFallbackValue(<String>[]));

  setUp(() {
    server = FakeCoreServer();
    supervisionApi = CoreSupervisionApi(
      http: CoreHttpClient(
        dio: Dio()..httpClientAdapter = server,
        config: CoreApiConfig(baseUri: Uri.parse('https://core.example.test')),
      ),
    );
    groupRulesApi = CoreGroupRulesApi(http: server.httpClient);
    personResolver = MockPersonDirectoryResolver();
    when(
      () => personResolver.resolveAll(any()),
    ).thenAnswer((_) async => const {});
    followUpOff = FakeFeatureFlagsRepo();
    followUpOn = FakeFeatureFlagsRepo(enableSpiritualNotebookSupervision: true);
  });

  group('while follow-up is off', () {
    blocTest<ServantClassFiguresCubit, ServantClassFiguresState>(
      '«فصلي» on the home says «قريبا» and reads nothing of the class',
      build: () => ServantClassFiguresCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOff,
      ),
      act: (cubit) => cubit.load(classCohort),
      verify: (cubit) {
        expect(cubit.state, const ServantClassFiguresComingSoon());
        expect(server.requests, isEmpty);
      },
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'opening a class says «قريبا» and reads nothing of it',
      build: () => ServantCohortCubit(
        supervisionApi: supervisionApi,
        personResolver: personResolver,
        featureFlags: followUpOff,
      ),
      act: (cubit) => cubit.loadCohort(classCohort),
      verify: (cubit) {
        expect(cubit.state, const ServantCohortComingSoon());
        expect(server.requests, isEmpty);
      },
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      '«شجّع المحتاجين» sends nothing',
      build: () => ServantCohortCubit(
        supervisionApi: supervisionApi,
        personResolver: personResolver,
        featureFlags: followUpOff,
      ),
      seed: () => loadedCohort,
      act: (cubit) => cubit.encourageAllNeeding(text: 'وحشتونا'),
      verify: (_) => expect(server.requests, isEmpty),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      "opening a member's page says «قريبا» and reads nothing of him",
      build: () => ServantMemberCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOff,
      ),
      act: (cubit) => cubit.loadPerson(personRef),
      verify: (cubit) {
        expect(cubit.state, const ServantMemberComingSoon());
        expect(server.requests, isEmpty);
      },
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      "one of a member's days is not read",
      build: () => ServantMemberCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOff,
      ),
      act: (cubit) async {
        expect(await cubit.tryFetchPersonDay(personRef, '2026-12-01'), isNull);
      },
      verify: (_) => expect(server.requests, isEmpty),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      'encouraging a member sends nothing',
      build: () => ServantMemberCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOff,
      ),
      seed: () => loadedMember,
      act: (cubit) => cubit.sendEncouragement(
        cohortId: classCohort.id,
        personRef: personRef,
      ),
      verify: (_) => expect(server.requests, isEmpty),
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      "a member's rule says «قريبا» and is not read",
      build: () => ServantMemberRuleCubit(
        personRef: personRef,
        cohort: classCohort,
        supervisionApi: supervisionApi,
        groupRulesApi: groupRulesApi,
        role: ruleSetter,
        featureFlags: followUpOff,
      ),
      act: (cubit) => cubit.loadRule(),
      verify: (cubit) {
        expect(cubit.state, const ServantMemberRuleComingSoon());
        expect(server.requests, isEmpty);
      },
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      "a member's rule is not changed",
      build: () => ServantMemberRuleCubit(
        personRef: personRef,
        cohort: classCohort,
        supervisionApi: supervisionApi,
        groupRulesApi: groupRulesApi,
        role: ruleSetter,
        featureFlags: followUpOff,
      ),
      seed: () => loadedRule,
      act: (cubit) => cubit.saveRule(),
      verify: (_) => expect(server.requests, isEmpty),
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      "changing a member's level says «قريبا» and sends nothing",
      build: () => ServantMemberCubit(
        cohort: classCohort,
        readRole: () => ruleSetter,
        supervisionApi: supervisionApi,
        featureFlags: followUpOff,
      ),
      seed: () => const ServantMemberUnlinked(canSetLevel: true),
      act: (cubit) => cubit.setLevel(
        personRef,
        const LevelAndPart(level: 2, part: 1),
      ),
      verify: (cubit) {
        expect(cubit.state, const ServantMemberComingSoon());
        expect(server.requests, isEmpty);
      },
    );

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      'the points board says «قريبا» and is not read',
      build: () => ServantLeaderboardCubit(
        supervisionApi: supervisionApi,
        personResolver: personResolver,
        featureFlags: followUpOff,
      ),
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state, isA<ServantLeaderboardComingSoon>());
        expect(server.requests, isEmpty);
      },
    );
  });

  group('while follow-up is on', () {
    blocTest<ServantClassFiguresCubit, ServantClassFiguresState>(
      '«فصلي» on the home reads how the class did today',
      setUp: () => server.reply(summaryPath, [
        const FakeCoreReply(200, {'cohort_id': 'cohort-1', 'items': []}),
      ]),
      build: () => ServantClassFiguresCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOn,
      ),
      act: (cubit) => cubit.load(classCohort),
      verify: (cubit) {
        expect(cubit.state, isA<ServantClassFiguresLoaded>());
        expect(server.requestsTo(summaryPath), hasLength(1));
      },
    );

    blocTest<ServantCohortCubit, ServantCohortState>(
      'opening a class reads its members',
      setUp: () => server.reply(summaryPath, [
        const FakeCoreReply(200, {'cohort_id': 'cohort-1', 'items': []}),
      ]),
      build: () => ServantCohortCubit(
        supervisionApi: supervisionApi,
        personResolver: personResolver,
        featureFlags: followUpOn,
      ),
      act: (cubit) => cubit.loadCohort(classCohort),
      verify: (cubit) {
        expect(cubit.state, isA<ServantCohortLoaded>());
        expect(server.requestsTo(summaryPath), hasLength(1));
      },
    );

    blocTest<ServantMemberCubit, ServantMemberState>(
      "opening a member's page reads him",
      setUp: () => server.reply(personSummaryPath, [
        const FakeCoreReply(200, {'person_ref': personRef, 'linked': false}),
      ]),
      build: () => ServantMemberCubit(
        supervisionApi: supervisionApi,
        featureFlags: followUpOn,
      ),
      act: (cubit) => cubit.loadPerson(personRef),
      verify: (cubit) {
        expect(cubit.state, const ServantMemberUnlinked());
        expect(server.requestsTo(personSummaryPath), hasLength(1));
      },
    );

    blocTest<ServantMemberRuleCubit, ServantMemberRuleState>(
      "a member's rule is read",
      setUp: () => server.reply(rulePath, [const FakeCoreReply(200, {})]),
      build: () => ServantMemberRuleCubit(
        personRef: personRef,
        cohort: classCohort,
        supervisionApi: supervisionApi,
        groupRulesApi: groupRulesApi,
        role: ruleSetter,
        featureFlags: followUpOn,
      ),
      act: (cubit) => cubit.loadRule(),
      verify: (cubit) {
        expect(cubit.state, isA<ServantMemberRuleLoaded>());
        expect(server.requestsTo(rulePath), hasLength(1));
      },
    );

    blocTest<ServantLeaderboardCubit, ServantLeaderboardState>(
      'the points board is read',
      setUp: () => server.reply(leaderboardPath, [
        const FakeCoreReply(200, {'items': []}),
      ]),
      build: () => ServantLeaderboardCubit(
        supervisionApi: supervisionApi,
        personResolver: personResolver,
        featureFlags: followUpOn,
      ),
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state, isA<ServantLeaderboardLoaded>());
        expect(server.requestsTo(leaderboardPath), hasLength(1));
      },
    );
  });
}
