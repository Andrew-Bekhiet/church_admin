import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_notebook_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/notebook_skeleton.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_day_questions.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_app_bar.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../test_provider_scope.dart';
import '../../support/fake_core_server.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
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
    bool answersQuestions = false,
    FakeCoreServer? questionsServer,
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
        FakeFeatureFlagsRepo(
          isSpiritualNotebookBeta: isBeta,
          enableSpiritualNotebookRuleQuestions: answersQuestions,
        ),
      ),
      connectivityServiceProvider.overrideWithValue(connectivity),
      if (questionsServer case final server?)
        coreQuestionsApiProvider.overrideWithValue(
          CoreQuestionsApi(http: server.httpClient),
        ),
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
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );

      await tester.tap(find.byKey(ServantNotebookAppBarKeys.medalsButton));
      await tester.pump();

      expect(
        router.router.stack.last,
        ServantOwnMedalsRoute(profileId: profile.id),
      );
    });

    final card = find.byKey(ServantDayQuestionsKeys.cardFor('q_0a1b2c3d'));

    Future<KaiselRouterConfig<AppRoute>> pumpDayWithQuestion(
      WidgetTester tester, {
      required bool answersQuestions,
    }) async {
      install(
        bootstrapState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: CoreProfile(
            id: 'profile-1',
            displayName: 'مينا',
            role: CoreProfileRole.self,
            features: {CoreFeature.notebook, CoreFeature.ruleQuestions},
            pinProtected: false,
          ),
        ),
        answersQuestions: answersQuestions,
      );
      when(() => notebookApi.getDay(any(), any())).thenAnswer(
        (invocation) async => DayView.fromJson({
          'day': invocation.positionalArguments[1],
          'editable': true,
          'items': [
            {
              'key': 'q_0a1b2c3d',
              'type': 'check',
              'target': 1,
              'question': {'text': 'موقف حسّيت فيه بربنا؟'},
            },
          ],
        }),
      );
      when(
        () => notebookApi.getDayRange(
          any(),
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) async => const []);
      when(
        () => notebookApi.getFollowers(any()),
      ).thenAnswer((_) async => const []);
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

      return router;
    }

    testWidgets('a question shows while questions are on', (tester) async {
      await pumpDayWithQuestion(tester, answersQuestions: true);

      expect(card, findsOneWidget);
    });

    testWidgets('a question is hidden while questions are off', (tester) async {
      await pumpDayWithQuestion(tester, answersQuestions: false);

      expect(card, findsNothing);
    });

    testWidgets('two taps on a question open one screen', (tester) async {
      final router = await pumpDayWithQuestion(tester, answersQuestions: true);
      await tester.ensureVisible(card);
      await tester.pumpAndSettle();

      await tester.tap(card);
      await tester.tap(card);
      await tester.pumpAndSettle();

      expect(router.router.stack, [
        const ServantNotebookRoute(),
        isA<AnswerQuestionRoute>(),
      ]);
    });
  });
}
