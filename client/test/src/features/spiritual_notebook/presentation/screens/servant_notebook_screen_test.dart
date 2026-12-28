import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  const profile = ServantNotebookCubitFixture.profile;

  late MockSpiritualNotebookBootstrapCubit bootstrap;
  late MockCoreNotebookApi notebookApi;

  void install({
    required SpiritualNotebookBootstrapState bootstrapState,
    bool isBeta = true,
  }) {
    notebookApi = MockCoreNotebookApi();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: bootstrapState,
    );
    final connectivity = MockConnectivityService();
    when(
      () => connectivity.connectivityStream,
    ).thenAnswer((_) => BehaviorSubject.seeded(true).stream);
    SharedPreferences.setMockInitialValues({});
    initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      offlineMarkQueueProvider.overrideWithValue(OfflineMarkQueue()),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(isSpiritualNotebookBeta: isBeta),
      ),
      connectivityServiceProvider.overrideWithValue(connectivity),
    ]);
  }

  Future<void> pumpScreen(WidgetTester tester) => SpiritualNotebookTestApp.pump(
    tester,
    BlocProvider<SpiritualNotebookBootstrapCubit>.value(
      value: bootstrap,
      child: const ServantNotebookScreen(),
    ),
    disableAnimations: true,
  );

  tearDown(resetGlobalProviderContainer);

  group('ServantNotebookScreen', () {
    for (final isBeta in [true, false]) {
      testWidgets('the title shows «بيتا» only while spiritual_notebook_beta '
          'is on ($isBeta)', (tester) async {
        install(
          bootstrapState: const SpiritualNotebookBootstrapLoading(),
          isBeta: isBeta,
        );

        await pumpScreen(tester);

        expect(
          find.byKey(ServantNotebookAppBarKeys.betaTag),
          isBeta ? findsOneWidget : findsNothing,
        );
      });
    }

    testWidgets('«نوتتي» holds its place while the account is read', (
      tester,
    ) async {
      install(bootstrapState: const SpiritualNotebookBootstrapLoading());

      await pumpScreen(tester);

      expect(
        find.descendant(
          of: find.byKey(ServantNotebookScreenKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('«نوتتي» holds its place while the day is read', (
      tester,
    ) async {
      install(
        bootstrapState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: profile,
        ),
      );
      when(
        () => notebookApi.getDay(profile.id, any()),
      ).thenAnswer((_) => Completer<Never>().future);
      when(
        () => notebookApi.getDayRange(
          profile.id,
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) => Completer<Never>().future);

      await pumpScreen(tester);
      await tester.pump();

      expect(
        find.descendant(
          of: find.byKey(ServantNotebookScreenKeys.loading),
          matching: find.byKey(NotebookSkeletonKeys.blockFor(0, 0)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a profile without the notebook is told it is off, not that '
        'it failed', (tester) async {
      install(
        bootstrapState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: CoreProfile(
            id: 'profile-1',
            displayName: 'مينا',
            role: CoreProfileRole.self,
            features: {},
            pinProtected: false,
          ),
        ),
      );

      await pumpScreen(tester);

      expect(find.byKey(ServantNotebookScreenKeys.notebookOff), findsOneWidget);
      expect(find.byKey(ServantNotebookScreenKeys.loadFailed), findsNothing);
    });

    testWidgets('the medals button opens his own medals at their address', (
      tester,
    ) async {
      install(
        bootstrapState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: profile,
        ),
      );
      when(
        () => notebookApi.getDay(profile.id, any()),
      ).thenAnswer((_) => Completer<DayView>().future);
      when(
        () => notebookApi.getDayRange(
          profile.id,
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) => Completer<List<DayRangeItem>>().future);
      final router = KaiselRouterConfig<AppRoute>(
        initial: const ServantNotebookRoute(),
        builder: (context, route) => switch (route) {
          ServantNotebookRoute() =>
            BlocProvider<SpiritualNotebookBootstrapCubit>.value(
              value: bootstrap,
              child: const ServantNotebookScreen(),
            ),
          _ => const Scaffold(),
        },
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(MaterialApp.router(routerConfig: router));

      await tester.tap(find.byKey(ServantNotebookAppBarKeys.medalsButton));
      await tester.pump();

      expect(
        router.router.stack.last,
        ServantOwnMedalsRoute(profileId: profile.id),
      );
    });
  });
}
