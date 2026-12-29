import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/connectivity_service.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/offline_mark_queue.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/stored_answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/answer_question_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_notebook_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/day_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_day_questions.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rxdart/rxdart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../support/fake_core_server.dart';
import '../../support/mock_spiritual_notebook_bootstrap_cubit.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';
import '../../support/tap_key.dart';

class MockConnectivityService extends Mock implements ConnectivityService {}

void main() {
  late ProviderContainer container;
  const seen = SeenQuestion(
    text: 'موقف حسّيت فيه بربنا؟',
    visibility: AnswerVisibility.private,
  );
  late MockSpiritualNotebookBootstrapCubit bootstrap;
  late MockCoreNotebookApi notebookApi;

  void install({
    required SpiritualNotebookBootstrapState bootstrapState,
    required FakeCoreServer questionsServer,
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
    container = initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      offlineMarkQueueProvider.overrideWithValue(OfflineMarkQueue()),
      spiritualNotebookBootstrapCubitProvider.overrideWithValue(bootstrap),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(
          enableSpiritualNotebookRuleQuestions: true,
        ),
      ),
      connectivityServiceProvider.overrideWithValue(connectivity),
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: questionsServer.httpClient),
      ),
    ]);
  }

  tearDown(resetGlobalProviderContainer);

  group('ServantNotebookScreen questions', () {
    Future<KaiselRouterConfig<AppRoute>> pumpDayWithQuestion(
      WidgetTester tester, {
      required bool Function() isEditable,
      required bool Function() isReachable,
      FakeCoreServer? server,
      AnswerDraft? waiting,
    }) async {
      final today = CairoDay.today().wire;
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
        questionsServer: server ?? FakeCoreServer(),
      );
      if (waiting != null) {
        await AnswerDraftStore(
          loggingService: container.read(loggingServiceProvider),
        ).write(
          AnswerDraftId(
            profileId: 'profile-1',
            day: today,
            itemKey: 'q_0a1b2c3d',
          ),
          StoredAnswerDraft(seen: seen, draft: waiting),
        );
      }
      when(() => notebookApi.getDay(any(), any())).thenAnswer((_) async {
        if (!isReachable()) {
          throw const CoreNetworkException(message: 'offline');
        }

        return DayView.fromJson({
          'day': today,
          'editable': isEditable(),
          'items': [
            {
              'key': 'q_0a1b2c3d',
              'type': 'check',
              'target': 1,
              'question': {'text': 'موقف حسّيت فيه بربنا؟'},
            },
          ],
        });
      });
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
          AnswerQuestionRoute() => route.build(context),
          _ => const Scaffold(),
        },
      );
      addTearDown(router.dispose);
      await SpiritualNotebookTestApp.pump(
        tester,
        Router(
          routerDelegate: router.routerDelegate,
          backButtonDispatcher: RootBackButtonDispatcher(),
        ),
        disableAnimations: true,
      );
      await tester.pumpAndSettle();

      return router;
    }

    final card = find.byKey(ServantDayQuestionsKeys.cardFor('q_0a1b2c3d'));

    testWidgets('a saved answer shows even when the day cannot be read again', (
      tester,
    ) async {
      var isReachable = true;
      final server = FakeCoreServer()
        ..reply(
          '/v1/profiles/profile-1/days/${CairoDay.today().wire}/answers/'
          'q_0a1b2c3d',
          [
            FakeCoreReply(200, {
              'day': CairoDay.today().wire,
              'editable': true,
              'items': [
                {
                  'key': 'q_0a1b2c3d',
                  'type': 'check',
                  'target': 1,
                  'question': {'text': 'موقف حسّيت فيه بربنا؟'},
                  'answer': {'text': 'في القداس'},
                },
              ],
            }),
          ],
        );
      await pumpDayWithQuestion(
        tester,
        isEditable: () => true,
        isReachable: () => isReachable,
        server: server,
      );
      await tester.tapKey(ServantDayQuestionsKeys.cardFor('q_0a1b2c3d'));
      await tester.enterText(
        find.byKey(AnswerQuestionScreenKeys.text),
        'في القداس',
      );
      await tester.pumpAndSettle();
      isReachable = false;

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        tester
            .widget<Text>(
              find.descendant(
                of: card,
                matching: find.byKey(DayQuestionCardKeys.answer),
              ),
            )
            .data,
        'في القداس',
      );
    });

    testWidgets(
      'a day that closes under the leaving question keeps his words',
      (
        tester,
      ) async {
        var isEditable = true;
        final reply = Completer<FakeCoreReply>();
        final server = FakeCoreServer()
          ..reply(
            '/v1/profiles/profile-1/days/${CairoDay.today().wire}/answers/'
            'q_0a1b2c3d',
            [reply.future],
          );
        await pumpDayWithQuestion(
          tester,
          isEditable: () => isEditable,
          isReachable: () => true,
          server: server,
        );
        await tester.tapKey(ServantDayQuestionsKeys.cardFor('q_0a1b2c3d'));
        await tester.enterText(
          find.byKey(AnswerQuestionScreenKeys.text),
          'كلامي',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(RuleSaveBarKeys.save));
        await tester.pump();
        await tester.binding.handlePopRoute();
        await tester.pump(const Duration(seconds: 1));
        isEditable = false;
        reply.complete(FakeCoreReply.error(409, 'conflict'));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
        await tester.pumpAndSettle();

        expect(find.byKey(DayQuestionCardKeys.waiting), findsOneWidget);
        expect(find.byKey(DayQuestionCardKeys.open), findsOneWidget);
      },
    );

    testWidgets('words waiting on a closed day open, and go once he left', (
      tester,
    ) async {
      await pumpDayWithQuestion(
        tester,
        isEditable: () => false,
        isReachable: () => true,
        waiting: const AnswerDraft(text: 'كلامي'),
      );
      expect(find.byKey(DayQuestionCardKeys.waiting), findsOneWidget);

      await tester.tapKey(DayQuestionCardKeys.open);
      expect(
        tester
            .widget<TextField>(find.byKey(AnswerQuestionScreenKeys.text))
            .controller
            ?.text,
        'كلامي',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.pumpAndSettle();

      expect(card, findsOneWidget);
      expect(find.byKey(DayQuestionCardKeys.waiting), findsNothing);
      expect(find.byKey(DayQuestionCardKeys.open), findsNothing);
    });
  });
}
