import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  void install({
    required SpiritualNotebookBootstrapState bootstrapState,
    bool isBeta = true,
  }) {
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
      coreNotebookApiProvider.overrideWithValue(MockCoreNotebookApi()),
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
  });
}
