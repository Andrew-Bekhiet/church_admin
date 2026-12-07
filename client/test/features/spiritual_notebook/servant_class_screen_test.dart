import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../src/utils.dart';
import 'helpers/pump_spiritual_notebook.dart';

class MockCoreSupervisionApi extends Mock implements CoreSupervisionApi {}

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

class MockHomeCubit extends MockCubit<HomeState> implements HomeCubit {}

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  final summaryTabShown = HomeState(
    mode: HomeMode.spiritualNotebook,
    tabs: HomeMode.spiritualNotebook.tabs,
    currentTabIndex: HomeMode.spiritualNotebook.tabs.indexOf(HomeTab.summary),
    listTypes: const {},
    hero: HomeHero.forSeason(null),
  );
  final classTabShown = HomeState(
    mode: HomeMode.spiritualNotebook,
    tabs: HomeMode.spiritualNotebook.tabs,
    currentTabIndex: HomeMode.spiritualNotebook.tabs.indexOf(
      HomeTab.servantClass,
    ),
    listTypes: const {},
    hero: HomeHero.forSeason(null),
  );

  late MockCoreSupervisionApi supervisionApi;
  late MockHomeCubit homeCubit;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  setUpAll(() {
    registerFallbackValue(<String>[]);
    registerFallbackValue(LeaderboardPeriod.year);
  });

  setUp(() {
    supervisionApi = MockCoreSupervisionApi();
    final personResolver = MockPersonDirectoryResolver();
    homeCubit = MockHomeCubit();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    when(
      () => personResolver.resolveAll(any()),
    ).thenAnswer((_) async => const {});
    when(() => supervisionApi.getCohortSummary(classCohort.id)).thenAnswer(
      (_) async => CohortSummary(
        cohortId: classCohort.id,
        day: '2026-12-01',
        items: const [],
      ),
    );
    when(
      () => supervisionApi.getLinkRequests(classCohort.id),
    ).thenAnswer((_) async => const []);
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [classCohort],
        selectedCohort: classCohort,
      ),
    );
    initGlobalProviderContainer([
      coreSupervisionApiProvider.overrideWithValue(supervisionApi),
      personDirectoryResolverProvider.overrideWithValue(personResolver),
    ]);
  });
  tearDown(defaultTearDown);

  testWidgets('the class is not read while another tab is shown, so no one '
      'is logged as viewed', (tester) async {
    whenListen(
      homeCubit,
      const Stream<HomeState>.empty(),
      initialState: summaryTabShown,
    );

    await pumpSpiritualNotebookApp(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<HomeCubit>.value(value: homeCubit),
          BlocProvider<SpiritualNotebookBootstrapCubit>.value(value: bootstrap),
        ],
        child: const ServantClassScreen(),
      ),
    );
    await tester.pump();

    verifyNever(() => supervisionApi.getCohortSummary(any()));
  });

  testWidgets('the class is read once its tab is shown', (tester) async {
    whenListen(
      homeCubit,
      Stream.value(classTabShown),
      initialState: summaryTabShown,
    );

    await pumpSpiritualNotebookApp(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<HomeCubit>.value(value: homeCubit),
          BlocProvider<SpiritualNotebookBootstrapCubit>.value(value: bootstrap),
        ],
        child: const ServantClassScreen(),
      ),
    );
    await tester.pump();

    verify(() => supervisionApi.getCohortSummary(classCohort.id));
  });

  testWidgets('a class whose points board is off loses its board card', (
    tester,
  ) async {
    when(
      () => supervisionApi.getLeaderboard(
        period: any(named: 'period'),
        studyYear: any(named: 'studyYear'),
      ),
    ).thenThrow(const CoreFeatureDisabledException(message: ''));
    whenListen(
      homeCubit,
      const Stream<HomeState>.empty(),
      initialState: classTabShown,
    );
    await pumpSpiritualNotebookApp(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<HomeCubit>.value(value: homeCubit),
          BlocProvider<SpiritualNotebookBootstrapCubit>.value(value: bootstrap),
        ],
        child: const ServantClassScreen(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(
      find.byKey(ServantCohortContentKeys.leaderboardCard),
    );
    await tester.tap(find.byKey(ServantCohortContentKeys.leaderboardCard));
    await tester.pumpAndSettle();

    expect(
      find.byKey(ServantCohortContentKeys.statPendingRequests),
      findsOneWidget,
    );
    expect(
      find.byKey(ServantCohortContentKeys.leaderboardCard),
      findsNothing,
    );
  });
}
