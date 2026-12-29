import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/answer_question_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../test_provider_scope.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';

class _MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

void main() {
  late ProviderContainer container;
  const day = '2026-12-22';
  const id = AnswerDraftId(
    profileId: 'profile-1',
    day: day,
    itemKey: 'q_0a1b2c3d',
  );
  const answerPath = '/v1/profiles/profile-1/days/$day/answers/q_0a1b2c3d';
  const held = FakeCoreReply(200, {
    'day': day,
    'items': [
      {
        'key': 'q_0a1b2c3d',
        'answer': {'text': 'في القداس'},
      },
    ],
  });
  const route = AnswerQuestionRoute(
    profileId: 'profile-1',
    question: QuestionToAnswer(
      day: day,
      itemKey: 'q_0a1b2c3d',
      seen: SeenQuestion(
        text: 'موقف حسّيت فيه بربنا؟',
        visibility: AnswerVisibility.private,
      ),
      answerKind: AnswerKind.text,
      isEditable: true,
    ),
  );

  late KaiselRouterConfig<AppRoute> router;
  late FakeCoreServer server;
  late Future<DayView?> closedWith;

  Future<void> pump(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    server = FakeCoreServer();
    final notebookApi = _MockCoreNotebookApi();
    when(
      () => notebookApi.getFollowers(any()),
    ).thenAnswer((_) async => const []);
    container = initGlobalProviderContainer([
      coreNotebookApiProvider.overrideWithValue(notebookApi),
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: server.httpClient),
      ),
    ]);
    router = KaiselRouterConfig<AppRoute>(
      initial: const ServantNotebookRoute(),
      builder: (context, shown) => switch (shown) {
        AnswerQuestionRoute() => shown.build(context),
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
    closedWith = router.router.pushForResult<DayView>(route);
    await tester.pumpAndSettle();
  }

  tearDown(defaultTearDown);

  testWidgets('words he typed and saved close it without asking', (
    tester,
  ) async {
    await pump(tester);
    server.reply(answerPath, [held]);
    await tester.enterText(
      find.byKey(AnswerQuestionScreenKeys.text),
      'في القداس',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(RuleSaveBarKeys.save));
    await tester.pumpAndSettle();

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsNothing);
    expect(router.router.stack.last, const ServantNotebookRoute());
  });

  testWidgets('a save that lands late leaves the page opened over it', (
    tester,
  ) async {
    await pump(tester);
    final reply = Completer<FakeCoreReply>();
    server.reply(answerPath, [reply.future]);
    await tester.enterText(
      find.byKey(AnswerQuestionScreenKeys.text),
      'في القداس',
    );
    await tester.tap(find.byKey(RuleSaveBarKeys.save));
    await tester.pump();
    router.router.push(const SettingsRoute()).ignore();
    await tester.pump(const Duration(seconds: 1));

    reply.complete(held);
    await tester.pumpAndSettle();

    expect(router.router.stack, [
      const ServantNotebookRoute(),
      route,
      const SettingsRoute(),
    ]);
  });

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(AnswerQuestionScreenKeys.text), text);
    await tester.pumpAndSettle();
  }

  Future<void> goBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('a reply that lands while the screen goes out keeps his words', (
    tester,
  ) async {
    await pump(tester);
    final reply = Completer<FakeCoreReply>();
    server.reply(answerPath, [reply.future]);
    await type(tester, 'في القداس');
    await tester.tap(find.byKey(RuleSaveBarKeys.save));
    await tester.pump();
    await tester.binding.handlePopRoute();
    // A save on its way never settles.
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.byKey(AnswerQuestionScreenKeys.text), findsOneWidget);

    reply.complete(held);
    await tester.pumpAndSettle();

    expect(
      (await AnswerDraftStore(
        loggingService: container.read(loggingServiceProvider),
      ).read(id))?.draft.text,
      'في القداس',
    );
  });

  for (final (name, typedAfter) in [
    ('at once', null),
    ('after typing on', 'وبعده'),
  ]) {
    testWidgets('a screen left $name after its save closes with the day', (
      tester,
    ) async {
      await pump(tester);
      final reply = Completer<FakeCoreReply>();
      server.reply(answerPath, [reply.future]);
      await type(tester, 'في القداس');
      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.pump();
      router.router.push(const SettingsRoute()).ignore();
      await tester.pump(const Duration(seconds: 1));
      reply.complete(held);
      await tester.pumpAndSettle();
      await goBack(tester);
      if (typedAfter != null) await type(tester, typedAfter);

      await goBack(tester);
      if (typedAfter != null) {
        await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
        await tester.pumpAndSettle();
      }

      expect(router.router.stack.last, const ServantNotebookRoute());
      expect((await closedWith)?.items.single.answer?.text, 'في القداس');
    });
  }

  testWidgets('leaving words not saved says until when, then closes', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byKey(AnswerQuestionScreenKeys.text), 'كلامي');
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(ConfirmationDialogKeys.explanation)).data,
      contains('طول ما اليوم مفتوح'),
    );

    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pumpAndSettle();

    expect(router.router.stack.last, const ServantNotebookRoute());
    expect('$route', isNot(contains('موقف')));
  });
}
