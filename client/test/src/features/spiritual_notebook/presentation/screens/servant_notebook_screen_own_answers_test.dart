import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_notebook_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/day_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_app_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  late MockSpiritualNotebookBootstrapCubit bootstrap;
  late MockCoreNotebookApi notebookApi;

  void dayHolds(List<Object> items) =>
      when(() => notebookApi.getDay(any(), any())).thenAnswer(
        (invocation) async => DayView.fromJson({
          'day': invocation.positionalArguments[1],
          'editable': true,
          'items': items,
        }),
      );

  void install({required bool answersQuestions}) {
    notebookApi = MockCoreNotebookApi();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: const SpiritualNotebookBootstrapLoaded(
        cohorts: [],
        profile: CoreProfile(
          id: 'profile-1',
          displayName: 'مينا',
          role: CoreProfileRole.self,
          features: {CoreFeature.notebook, CoreFeature.ruleQuestions},
          pinProtected: false,
        ),
      ),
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
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookRuleQuestions: answersQuestions,
        ),
      ),
      connectivityServiceProvider.overrideWithValue(connectivity),
    ]);
    dayHolds(const []);
    when(
      () => notebookApi.getDayRange(
        any(),
        from: any(named: 'from'),
        to: any(named: 'to'),
      ),
    ).thenAnswer((_) async => const []);
  }

  Future<KaiselRouter<AppRoute>> pumpScreen(WidgetTester tester) async {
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
    await SpiritualNotebookTestApp.pump(
      tester,
      Router(routerDelegate: router.routerDelegate),
      disableAnimations: true,
    );
    await tester.pumpAndSettle();

    return router.router;
  }

  tearDown(resetGlobalProviderContainer);

  group('ServantNotebookScreen «إجاباتي»', () {
    testWidgets('has no button for it while questions are off', (tester) async {
      install(answersQuestions: false);

      await pumpScreen(tester);

      expect(
        find.byKey(ServantNotebookAppBarKeys.ownAnswersButton),
        findsNothing,
      );
    });

    for (final (name, buttonKey, route) in const [
      (
        'opens it',
        ServantNotebookAppBarKeys.ownAnswersButton,
        OwnAnswersRoute(profileId: 'profile-1'),
      ),
      (
        '«قانوني» opens',
        ServantNotebookAppBarKeys.ownRuleButton,
        ServantOwnRuleRoute(profileId: 'profile-1', displayName: 'مينا'),
      ),
    ]) {
      testWidgets('$name once for two taps, and reads the day again on coming '
          'back', (tester) async {
        install(answersQuestions: true);
        final router = await pumpScreen(tester);
        final button = find.byKey(buttonKey);

        await tester.tap(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(router.stack, [const ServantNotebookRoute(), route]);
        expect(find.byKey(DayQuestionCardKeys.question), findsNothing);
        dayHolds(const [
          {
            'key': 'q_0a1b2c3d',
            'type': 'check',
            'target': 1,
            'question': {'text': 'موقف حسّيت فيه بربنا؟'},
          },
        ]);
        unawaited(router.pop());
        await tester.pumpAndSettle();

        expect(find.byKey(DayQuestionCardKeys.question), findsOneWidget);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(router.stack.last, route);
      });
    }
  });
}
