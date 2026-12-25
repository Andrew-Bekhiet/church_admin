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
  const offline = CoreNetworkException(message: 'offline');

  late MockCoreNotebookApi notebookApi;
  late MockCoreSupervisionApi supervisionApi;
  late MockCoreGroupRulesApi groupRulesApi;
  late MockSpiritualNotebookBootstrapCubit bootstrap;
  late StreamController<SpiritualNotebookBootstrapState> bootstrapStates;

  void bootstrapIs(SpiritualNotebookBootstrapState state) => whenListen(
    bootstrap,
    bootstrapStates.stream,
    initialState: state,
  );

  Finder skeletonAt(Key key) => find.descendant(
    of: find.byKey(key),
    matching: find.byKey(NotebookSkeletonKeys.pulse),
  );

  Future<void> pump(WidgetTester tester, Widget page) =>
      SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider<SpiritualNotebookBootstrapCubit>.value(
          value: bootstrap,
          child: page,
        ),
        disableAnimations: true,
      );

  Future<void> failTheCall(
    WidgetTester tester,
    Completer<Never> answer,
  ) async {
    answer.completeError(offline);
    await tester.pumpAndSettle();
  }

  Future<void> failTheClasses(WidgetTester tester) async {
    bootstrapStates.add(const SpiritualNotebookBootstrapFailed(error: offline));
    await tester.pumpAndSettle();
  }

  setUpAll(() => registerFallbackValue(<String>[]));

  setUp(() {
    notebookApi = MockCoreNotebookApi();
    supervisionApi = MockCoreSupervisionApi();
    groupRulesApi = MockCoreGroupRulesApi();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    bootstrapStates = StreamController.broadcast();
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

  tearDown(() async {
    await bootstrapStates.close();
    defaultTearDown();
  });

  group('A follow-up page that loads holds its place with blocks until it '
      'fails or arrives:', () {
    testWidgets("a member's rule", (tester) async {
      final answer = Completer<Never>();
      when(
        () => supervisionApi.getPersonRule(person.personRef),
      ).thenAnswer((_) => answer.future);
      await pump(
        tester,
        const ServantMemberRuleScreen(person: person, cohort: classCohort),
      );
      expect(skeletonAt(ServantMemberRuleScreenKeys.loading), findsOneWidget);

      await failTheCall(tester, answer);

      expect(find.byKey(ServantMemberRuleScreenKeys.loading), findsNothing);
    });

    testWidgets("a member's page", (tester) async {
      final answer = Completer<Never>();
      when(
        () => supervisionApi.getPersonSummary(person.personRef),
      ).thenAnswer((_) => answer.future);
      await pump(
        tester,
        const ServantMemberScreen(cohort: classCohort, person: person),
      );
      expect(skeletonAt(ServantMemberScreenKeys.loading), findsOneWidget);

      await failTheCall(tester, answer);

      expect(find.byKey(ServantMemberScreenKeys.loading), findsNothing);
    });

    testWidgets("the way to a member's page", (tester) async {
      bootstrapIs(const SpiritualNotebookBootstrapLoading());
      await pump(tester, const ServantMemberLookupScreen(person: person));
      expect(
        skeletonAt(ServantMemberLookupScreenKeys.loading),
        findsOneWidget,
      );

      await failTheClasses(tester);

      expect(find.byKey(ServantMemberLookupScreenKeys.loading), findsNothing);
    });

    testWidgets("a class's rules", (tester) async {
      final answer = Completer<Never>();
      when(
        () => groupRulesApi.getCohortRules(
          classCohort.id,
          includeEnded: any(named: 'includeEnded'),
        ),
      ).thenAnswer((_) => answer.future);
      await pump(tester, const CohortRulesScreen(cohort: classCohort));
      expect(skeletonAt(CohortRulesScreenKeys.loading), findsOneWidget);

      await failTheCall(tester, answer);

      expect(find.byKey(CohortRulesScreenKeys.loading), findsNothing);
    });

    testWidgets('the requests', (tester) async {
      final answer = Completer<Never>();
      when(
        () => supervisionApi.getCohorts(),
      ).thenAnswer((_) async => const [classCohort]);
      when(() => notebookApi.getProfiles()).thenAnswer((_) async => const []);
      when(
        () => supervisionApi.getLinkRequests(classCohort.id),
      ).thenAnswer((_) => answer.future);
      when(
        () => supervisionApi.getEditRequests(classCohort.id),
      ).thenAnswer((_) => answer.future);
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
      expect(skeletonAt(ServantRequestsScreenKeys.loading), findsOneWidget);

      await failTheCall(tester, answer);

      expect(find.byKey(ServantRequestsScreenKeys.loading), findsNothing);
    });

    testWidgets('«فصلي» while the classes are read', (tester) async {
      bootstrapIs(const SpiritualNotebookBootstrapLoading());
      await pump(tester, const ServantClassScreen());
      expect(skeletonAt(ServantClassScreenKeys.loading), findsOneWidget);

      await failTheClasses(tester);

      expect(find.byKey(ServantClassScreenKeys.loading), findsNothing);
    });

    testWidgets('the points board, under its filters', (tester) async {
      final board = Completer<LeaderboardData>();
      when(
        () => supervisionApi.getLeaderboard(),
      ).thenAnswer((_) => board.future);
      await pump(tester, const ServantLeaderboardScreen());
      expect(skeletonAt(ServantLeaderboardScreenKeys.loading), findsOneWidget);

      board.complete(
        const LeaderboardData(
          period: LeaderboardPeriod.year,
          studyYears: [],
          items: [],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(ServantLeaderboardScreenKeys.loading), findsNothing);
    });

    testWidgets("a class's follow-up, under its header", (tester) async {
      Widget content(ServantCohortState state) => ServantCohortContent(
        cohort: classCohort,
        state: state,
        onRefresh: () async {},
        onFilterSelected: (_) {},
        onMemberTap: (_) {},
      );
      await pump(tester, content(const ServantCohortLoading()));
      expect(skeletonAt(ServantCohortContentKeys.loading), findsOneWidget);

      await pump(tester, content(const ServantCohortLoadFailed(offline)));

      expect(find.byKey(ServantCohortContentKeys.loading), findsNothing);
    });
  });
}
