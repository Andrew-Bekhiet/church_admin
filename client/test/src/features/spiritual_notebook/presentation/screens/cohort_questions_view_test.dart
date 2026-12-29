import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/cohort_questions_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../fakes/fake_feature_flags_repo.dart';
import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  const fourth = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const fifth = CoreCohort(
    id: 'cohort-2',
    ref: 'cls:class-2',
    name: 'فصل خامسة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const fourthPath = '/v1/cohorts/cohort-1/questions';
  const fifthPath = '/v1/cohorts/cohort-2/questions';

  late FakeCoreServer server;
  late MockSpiritualNotebookBootstrapCubit bootstrap;

  FakeCoreReply questions(List<(String, String)> keysAndTexts) =>
      FakeCoreReply(200, {
        'items': [
          for (final (key, text) in keysAndTexts)
            {
              'key': key,
              'question': {'text': text, 'visibility': 'shared'},
              'weekdays': [0],
              'cohort_name': 'رابعة',
            },
        ],
      });

  void giveAccess({bool flag = true, bool feature = true}) {
    whenListen(
      bootstrap,
      const Stream<SpiritualNotebookBootstrapState>.empty(),
      initialState: SpiritualNotebookBootstrapLoaded(
        cohorts: const [fourth, fifth],
        selectedCohort: fourth,
        profile: CoreProfile(
          id: 'profile-1',
          displayName: 'مينا',
          role: CoreProfileRole.self,
          features: {if (feature) CoreFeature.ruleQuestions},
          pinProtected: false,
        ),
      ),
    );
    initGlobalProviderContainer([
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: server.httpClient),
      ),
      featureFlagsRepoProvider.overrideWithValue(
        FakeFeatureFlagsRepo(enableSpiritualNotebookRuleQuestions: flag),
      ),
    ]);
  }

  setUp(() {
    server = FakeCoreServer();
    bootstrap = MockSpiritualNotebookBootstrapCubit();
  });

  tearDown(defaultTearDown);

  Future<void> show(WidgetTester tester, CoreCohort cohort) =>
      SpiritualNotebookTestApp.pump(
        tester,
        BlocProvider<SpiritualNotebookBootstrapCubit>.value(
          value: bootstrap,
          child: CohortQuestionsView(cohort: cohort),
        ),
      );

  group('CohortQuestionsView', () {
    testWidgets(
      'lists the questions of the cohort, with who sees the answers',
      (
        tester,
      ) async {
        giveAccess();
        server.reply(fourthPath, [
          questions([('q_00000001', 'اتعلمت إيه؟')]),
        ]);

        await show(tester, fourth);
        await tester.pumpAndSettle();

        expect(
          tester
              .widget<Text>(
                find.byKey(CohortQuestionsViewKeys.textFor('q_00000001')),
              )
              .data,
          'اتعلمت إيه؟',
        );
        expect(
          tester
              .widget<Text>(
                find.byKey(CohortQuestionsViewKeys.lineFor('q_00000001')),
              )
              .data,
          'الإجابات بتوصل للخدام، رابعة',
        );
      },
    );

    for (final (code, key) in [
      ('feature_disabled', CohortQuestionsViewKeys.off),
      ('forbidden', CohortQuestionsViewKeys.forbidden),
    ]) {
      testWidgets('shows no question and no retry on 403 $code', (
        tester,
      ) async {
        giveAccess();
        server.reply(fourthPath, [FakeCoreReply.error(403, code)]);

        await show(tester, fourth);
        await tester.pumpAndSettle();

        expect(find.byKey(key), findsOneWidget);
        expect(find.byKey(CoreStatusViewKeys.action), findsNothing);
      });
    }

    testWidgets('offers to try again after a failure, and then lists the '
        'questions', (tester) async {
      giveAccess();
      server.reply(fourthPath, [
        const FakeCoreReply.offline(),
        questions([('q_00000001', 'اتعلمت إيه؟')]),
      ]);
      await show(tester, fourth);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(CoreStatusViewKeys.action));
      await tester.pumpAndSettle();

      expect(
        find.byKey(CohortQuestionsViewKeys.questionFor('q_00000001')),
        findsOneWidget,
      );
    });

    for (final (what, key, reply) in [
      (
        'questions are off',
        CohortQuestionsViewKeys.off,
        FakeCoreReply.error(403, 'feature_disabled'),
      ),
      (
        'the cohort is not his to read',
        CohortQuestionsViewKeys.forbidden,
        FakeCoreReply.error(403, 'forbidden'),
      ),
      (
        'the read failed',
        CoreStatusViewKeys.action,
        const FakeCoreReply.offline(),
      ),
      ('there is no question', CohortQuestionsViewKeys.empty, questions([])),
    ]) {
      testWidgets('says that $what without overflowing a small phone with '
          'large text', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 420)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(
          tester.platformDispatcher.clearTextScaleFactorTestValue,
        );
        giveAccess();
        server.reply(fourthPath, [reply]);

        await show(tester, fourth);
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.byKey(key));

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('says there is no question when the cohort has none', (
      tester,
    ) async {
      giveAccess();
      server.reply(fourthPath, [questions([])]);

      await show(tester, fourth);
      await tester.pumpAndSettle();

      expect(find.byKey(CohortQuestionsViewKeys.empty), findsOneWidget);
    });

    testWidgets('a question opens its answers, once for two taps', (
      tester,
    ) async {
      giveAccess();
      server.reply(fourthPath, [
        questions([('q_00000001', 'اتعلمت إيه؟')]),
      ]);
      final router = KaiselRouterConfig<AppRoute>(
        initial: const SettingsRoute(),
        builder: (context, route) => Scaffold(
          body: route is SettingsRoute
              ? BlocProvider<SpiritualNotebookBootstrapCubit>.value(
                  value: bootstrap,
                  child: const CohortQuestionsView(cohort: fourth),
                )
              : const SizedBox.shrink(),
        ),
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        TestProviderScope(
          child: TranslationProvider(
            child: MaterialApp.router(routerConfig: router),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final row = find.byKey(
        CohortQuestionsViewKeys.questionFor('q_00000001'),
      );
      await tester.tap(row);
      await tester.tap(row);
      await tester.pumpAndSettle();

      expect(
        router.router.stack.map((route) => route.runtimeType),
        [SettingsRoute, CohortAnswersRoute],
      );
    });

    testWidgets("another cohort's questions replace these, and a late answer "
        'for the first changes nothing', (tester) async {
      giveAccess();
      final held = Completer<FakeCoreReply>();
      server
        ..reply(fourthPath, [held.future])
        ..reply(fifthPath, [
          questions([('q_00000002', 'سؤال خامسة')]),
        ]);
      await show(tester, fourth);

      await show(tester, fifth);
      await tester.pumpAndSettle();
      held.complete(questions([('q_00000001', 'سؤال رابعة')]));
      await tester.pumpAndSettle();

      expect(
        find.byKey(CohortQuestionsViewKeys.questionFor('q_00000002')),
        findsOneWidget,
      );
      expect(
        find.byKey(CohortQuestionsViewKeys.questionFor('q_00000001')),
        findsNothing,
      );
    });
  });
}
