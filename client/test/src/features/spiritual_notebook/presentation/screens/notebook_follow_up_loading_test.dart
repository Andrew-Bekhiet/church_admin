import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../fakes/mock_auth_bloc.dart';
import '../../../../utils.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';
import '../../support/servant_requests_fixtures.dart';

class MockCoreGroupRulesApi extends Mock implements CoreGroupRulesApi {}

class MockCoreSessionCubit extends MockCubit<CoreSessionState>
    implements CoreSessionCubit {}

void main() {
  const classCohort = ServantRequestsFixtures.firstClass;
  const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو مينا',
  );

  late MockCoreNotebookApi notebookApi;
  late MockCoreSupervisionApi supervisionApi;
  late MockCoreGroupRulesApi groupRulesApi;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  void bootstrapIs(SpiritualNotebookBootstrapState state) => whenListen(
    bootstrap,
    const Stream<SpiritualNotebookBootstrapState>.empty(),
    initialState: state,
  );

  ({NotebookSkeletonShape shape, bool isPage}) layoutAt(
    WidgetTester tester,
    Key key,
  ) {
    final skeleton = tester.widget<NotebookSkeleton>(find.byKey(key));

    return (shape: skeleton.shape, isPage: skeleton.isPage);
  }

  Future<void> pump(WidgetTester tester, Widget page) =>
      SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider<SpiritualNotebookBootstrapCubit>.value(
          value: bootstrap,
          child: page,
        ),
        disableAnimations: true,
      );

  setUpAll(() => registerFallbackValue(<String>[]));

  setUp(() {
    notebookApi = MockCoreNotebookApi();
    supervisionApi = MockCoreSupervisionApi();
    groupRulesApi = MockCoreGroupRulesApi();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    bootstrapIs(
      const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
      ),
    );
    when(
      () => bootstrap.load(force: any(named: 'force')),
    ).thenAnswer((_) async {});
    final session = MockCoreSessionCubit();
    when(session.ensureSession).thenAnswer((_) async {});
    whenListen(
      session,
      const Stream<CoreSessionState>.empty(),
      initialState: CoreSessionReady(
        tokens: CoreSessionTokens(
          accessToken: 'access-1',
          refreshToken: 'refresh-1',
          expiresAt: DateTime.utc(2026, 12, 7, 12),
          accountId: 'account-1',
          firebaseUid: 'uid-servant-a',
        ),
      ),
    );
    final authBloc = MockAuthBloc();
    when(() => authBloc.currentUserData).thenReturn(
      const User(
        uid: 'servant-id',
        name: 'خادم',
        permissions: PermissionsSet.fromSet({UserPermission.approved}),
      ),
    );
    final resolver = MockPersonDirectoryResolver();
    when(() => resolver.resolveAll(any())).thenAnswer((_) async => const {});
    initGlobalProviderContainer([
      authBlocProvider.overrideWithValue(authBloc),
      coreGroupRulesApiProvider.overrideWithValue(groupRulesApi),
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      coreSessionCubitProvider.overrideWithValue(session),
      coreSupervisionApiProvider.overrideWithValue(supervisionApi),
      personDirectoryResolverProvider.overrideWithValue(resolver),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookSupervision: true,
          enableSpiritualNotebookGroupRules: true,
        ),
      ),
    ]);
  });

  tearDown(defaultTearDown);

  group('A follow-up page that loads holds its place with its blocks:', () {
    testWidgets("a member's rule", (tester) async {
      when(
        () => supervisionApi.getPersonRule(person.personRef),
      ).thenAnswer((_) => Completer<Never>().future);

      await pump(
        tester,
        const ServantMemberRuleScreen(person: person, cohort: classCohort),
      );

      expect(layoutAt(tester, ServantMemberRuleScreenKeys.loading), (
        shape: NotebookSkeletonShape.rule,
        isPage: true,
      ));
    });

    testWidgets("a member's page", (tester) async {
      when(
        () => supervisionApi.getPersonSummary(person.personRef),
      ).thenAnswer((_) => Completer<Never>().future);

      await pump(
        tester,
        const ServantMemberScreen(cohort: classCohort, person: person),
      );

      expect(layoutAt(tester, ServantMemberScreenKeys.loading), (
        shape: NotebookSkeletonShape.person,
        isPage: true,
      ));
    });

    testWidgets("the way to a member's page", (tester) async {
      bootstrapIs(const SpiritualNotebookBootstrapLoading());

      await pump(tester, const ServantMemberLookupScreen(person: person));

      expect(layoutAt(tester, ServantMemberLookupScreenKeys.loading), (
        shape: NotebookSkeletonShape.person,
        isPage: true,
      ));
    });

    testWidgets("a class's rules", (tester) async {
      when(
        () => groupRulesApi.getCohortRules(
          classCohort.id,
          includeEnded: any(named: 'includeEnded'),
        ),
      ).thenAnswer((_) => Completer<Never>().future);

      await pump(tester, const CohortRulesScreen(cohort: classCohort));

      expect(layoutAt(tester, CohortRulesScreenKeys.loading), (
        shape: NotebookSkeletonShape.cards,
        isPage: true,
      ));
    });

    testWidgets('the requests', (tester) async {
      when(
        () => supervisionApi.getCohorts(),
      ).thenAnswer((_) async => const [classCohort]);
      when(() => notebookApi.getProfiles()).thenAnswer((_) async => const []);
      when(
        () => supervisionApi.getLinkRequests(classCohort.id),
      ).thenAnswer((_) => Completer<Never>().future);
      when(
        () => supervisionApi.getEditRequests(classCohort.id),
      ).thenAnswer((_) => Completer<Never>().future);
      final classes = SpiritualNotebookBootstrapCubit(
        notebookApi: notebookApi,
        supervisionApi: supervisionApi,
        forbiddenResponses: const Stream.empty(),
        currentRole: () => const CoreUserRole(
          isPriest: false,
          churchWide: {CoreServantPermission.view},
          byCohortRef: {},
        ),
      );
      addTearDown(classes.close);
      await classes.load();

      await SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider.value(
          value: classes,
          child: const ServantRequestsScreen(),
        ),
        disableAnimations: true,
      );

      expect(layoutAt(tester, ServantRequestsScreenKeys.loading), (
        shape: NotebookSkeletonShape.cards,
        isPage: true,
      ));
    });

    testWidgets('«فصلي» while the classes are read', (tester) async {
      bootstrapIs(const SpiritualNotebookBootstrapLoading());

      await pump(tester, const ServantClassScreen());

      expect(layoutAt(tester, ServantClassScreenKeys.loading), (
        shape: NotebookSkeletonShape.rows,
        isPage: true,
      ));
    });

    testWidgets('the points board, under its filters', (tester) async {
      when(
        () => supervisionApi.getLeaderboard(),
      ).thenAnswer((_) => Completer<Never>().future);

      await pump(tester, const ServantLeaderboardScreen());

      expect(layoutAt(tester, ServantLeaderboardScreenKeys.loading), (
        shape: NotebookSkeletonShape.rows,
        isPage: false,
      ));
    });

    testWidgets("a class's follow-up, under its header", (tester) async {
      await pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: const ServantCohortLoading(),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
      );

      expect(layoutAt(tester, ServantCohortContentKeys.loading), (
        shape: NotebookSkeletonShape.rows,
        isPage: false,
      ));
    });
  });
}
