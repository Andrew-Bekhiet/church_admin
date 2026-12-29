import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/stored_answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/answer_question_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/verse_picker_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/answer_question_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  late ProviderContainer container;
  const seen = SeenQuestion(
    text: 'موقف حسّيت فيه بربنا؟',
    visibility: AnswerVisibility.shared,
  );
  const day = '2026-12-22';
  const id = AnswerDraftId(
    profileId: 'profile-1',
    day: day,
    itemKey: 'q_0a1b2c3d',
  );
  const dayPath = '/v1/profiles/profile-1/days/$day';
  const answerPath = '$dayPath/answers/q_0a1b2c3d';
  const followersPath = '/v1/profiles/profile-1/followers';
  const booksPath = '/v1/bible/books';
  const words = AnswerDraft(text: 'في القداس');
  const notAQuestion = FakeCoreReply(422, {
    'error': {
      'code': 'validation_failed',
      'message': 'This is not a question of that day',
    },
  });

  Map<String, Object?> dayJson({
    String visibility = 'shared',
    String? answered,
    bool editable = true,
    bool isGone = false,
  }) => {
    'day': day,
    'editable': editable,
    'items': [
      if (!isGone)
        {
          'key': 'q_0a1b2c3d',
          'type': 'check',
          'target': 1,
          'question': {
            'text': 'موقف حسّيت فيه بربنا؟',
            'answer_kind': 'text',
            'visibility': visibility,
          },
          if (answered != null)
            'answer': {'text': answered, 'visibility': visibility},
        },
    ],
  };

  late FakeCoreServer server;
  AnswerDraftStore? store;
  // Built inside the test: a store built in setUp would queue on a future of
  // the real zone, which the test's fake clock never runs.
  AnswerDraftStore drafts() => store ??= AnswerDraftStore(
    loggingService: container.read(loggingServiceProvider),
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    store = null;
    server = FakeCoreServer()
      ..reply(followersPath, [const FakeCoreReply(200, {})]);
    container = initGlobalProviderContainer([
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: server.httpClient),
      ),
      coreNotebookApiProvider.overrideWithValue(
        CoreNotebookApi(http: server.httpClient),
      ),
      coreGroupRulesApiProvider.overrideWithValue(
        CoreGroupRulesApi(http: server.httpClient),
      ),
      answerDraftStoreProvider.overrideWith((_) => drafts()),
    ]);
  });

  tearDown(defaultTearDown);

  Future<void> pump(
    WidgetTester tester, {
    AnswerKind kind = AnswerKind.text,
    DayAnswer? answer,
    bool isEditable = true,
  }) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      AnswerQuestionScreen(
        profileId: 'profile-1',
        question: QuestionToAnswer(
          day: day,
          itemKey: 'q_0a1b2c3d',
          seen: const SeenQuestion(
            text: 'موقف حسّيت فيه بربنا؟',
            visibility: AnswerVisibility.shared,
          ),
          answerKind: kind,
          answer: answer,
          isEditable: isEditable,
        ),
        onSaved: (_) {},
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> send(WidgetTester tester) async {
    await tester.enterText(
      find.byKey(AnswerQuestionScreenKeys.text),
      words.text,
    );
    await tester.pumpAndSettle();
    await tester.tapKey(RuleSaveBarKeys.save);
  }

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data ?? '';

  TextField field(WidgetTester tester) =>
      tester.widget<TextField>(find.byKey(AnswerQuestionScreenKeys.text));

  bool canSave(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byKey(RuleSaveBarKeys.save)).onPressed !=
      null;

  testWidgets('shows the question as it changed and lets him save again', (
    tester,
  ) async {
    server
      ..reply(answerPath, [FakeCoreReply.error(409, 'conflict')])
      ..reply(dayPath, [FakeCoreReply(200, dayJson(visibility: 'private'))]);
    await pump(tester);

    await send(tester);

    expect(
      textOf(tester, AnswerQuestionHeaderKeys.readers),
      'خاصة، محدش بيقراها غيرك',
    );
    expect(textOf(tester, RuleSaveBarKeys.error), contains('اتغيّر'));
    expect(canSave(tester), isTrue);
  });

  for (final (name, reply, read, said) in [
    (
      'the day closed',
      FakeCoreReply.error(409, 'conflict'),
      dayJson(editable: false),
      'اتقفل',
    ),
    ('the question went', notAQuestion, dayJson(isGone: true), 'اتشال'),
  ]) {
    testWidgets('when $name keeps the words to copy and turns saving off', (
      tester,
    ) async {
      server
        ..reply(answerPath, [reply])
        ..reply(dayPath, [FakeCoreReply(200, read)]);
      await pump(tester);

      await send(tester);

      expect(textOf(tester, RuleSaveBarKeys.error), contains(said));
      expect(field(tester).readOnly, isTrue);
      expect(field(tester).controller?.text, words.text);
      expect(canSave(tester), isFalse);
    });
  }

  testWidgets('shows the answer the Core holds instead of his', (tester) async {
    server.reply(answerPath, [
      FakeCoreReply(200, dayJson(answered: 'من التاني')),
    ]);
    await pump(tester);

    await send(tester);

    expect(textOf(tester, RuleSaveBarKeys.error), contains('زي ما كتبتها'));
    expect(find.byKey(AnswerQuestionHeaderKeys.newerAnswer), findsOneWidget);
  });

  testWidgets('shows a newer saved answer beside words kept from before', (
    tester,
  ) async {
    await drafts().write(
      id,
      const StoredAnswerDraft(
        seen: seen,
        draft: words,
        base: AnswerDraft(text: 'قديم'),
      ),
    );

    await pump(
      tester,
      answer: const DayAnswer(
        text: 'من التاني',
        visibility: AnswerVisibility.shared,
      ),
    );

    expect(find.byKey(AnswerQuestionHeaderKeys.newerAnswer), findsOneWidget);
    expect(field(tester).controller?.text, words.text);
  });

  testWidgets('shows words written under another reader and says so', (
    tester,
  ) async {
    await drafts().write(
      id,
      const StoredAnswerDraft(
        seen: SeenQuestion(
          text: 'موقف حسّيت فيه بربنا؟',
          visibility: AnswerVisibility.private,
        ),
        draft: words,
      ),
    );

    await pump(tester);

    expect(field(tester).controller?.text, words.text);
    expect(textOf(tester, RuleSaveBarKeys.error), contains('اتغيّر'));
    expect(server.requestsTo(answerPath), isEmpty);
  });

  testWidgets('of a closed day shows the words kept, to copy only', (
    tester,
  ) async {
    await drafts().write(id, const StoredAnswerDraft(seen: seen, draft: words));

    await pump(tester, isEditable: false);

    expect(field(tester).controller?.text, words.text);
    expect(field(tester).readOnly, isTrue);
    expect(canSave(tester), isFalse);
    expect(textOf(tester, RuleSaveBarKeys.error), contains('اتقفل'));
  });

  testWidgets(
    'keeps words he was not told he would lose when the day closes under the '
    'question before leaving',
    (tester) async {
      final reply = Completer<FakeCoreReply>();
      server
        ..reply(answerPath, [reply.future])
        ..reply(dayPath, [FakeCoreReply(200, dayJson(editable: false))]);
      await pump(tester);
      await tester.enterText(
        find.byKey(AnswerQuestionScreenKeys.text),
        words.text,
      );
      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      reply.complete(FakeCoreReply.error(409, 'conflict'));
      await tester.pumpAndSettle();

      await tester.tapKey(ConfirmationDialogKeys.confirmButton);

      expect((await drafts().read(id))?.draft, words);
    },
  );

  for (final (name, answer, said) in [
    (
      'with a saved answer says it is kept',
      const DayAnswer(text: 'سلام', visibility: AnswerVisibility.shared),
      'اليوم ده اتقفل، وإجابتك محفوظة',
    ),
    ('with no answer says only that', null, 'اليوم ده اتقفل'),
  ]) {
    testWidgets('of a closed day $name, without an error', (tester) async {
      await pump(tester, answer: answer, isEditable: false);

      expect(find.byKey(RuleSaveBarKeys.error), findsNothing);
      expect(textOf(tester, RuleSaveBarKeys.note), said);
      expect(canSave(tester), isFalse);
    });
  }

  testWidgets('says a saved question went without calling its answer lost', (
    tester,
  ) async {
    server
      ..reply(answerPath, [notAQuestion])
      ..reply(dayPath, [FakeCoreReply(200, dayJson(isGone: true))]);
    await pump(
      tester,
      answer: const DayAnswer(
        text: 'سلام',
        visibility: AnswerVisibility.shared,
      ),
    );

    await tester.tapKey(RuleSaveBarKeys.save);

    expect(find.byKey(RuleSaveBarKeys.error), findsNothing);
    expect(textOf(tester, RuleSaveBarKeys.note), 'السؤال ده اتشال من يومك');
  });

  testWidgets('asks for the readers again', (tester) async {
    server.reply(followersPath, [
      const FakeCoreReply.offline(),
      const FakeCoreReply(200, {
        'items': [
          {
            'name': 'مينا',
            'permissions': ['view'],
          },
        ],
      }),
    ]);
    await pump(tester);

    await tester.tapKey(AnswerQuestionHeaderKeys.retryReaders);

    expect(
      textOf(tester, AnswerQuestionHeaderKeys.readers),
      'بتوصل لخدامك، مينا هيقراها',
    );
  });

  testWidgets('says the books did not come, in the verse sheet', (
    tester,
  ) async {
    server.reply(booksPath, [const FakeCoreReply.offline()]);
    await pump(tester, kind: AnswerKind.verseText);

    await tester.tapKey(AnswerQuestionScreenKeys.verse);

    expect(find.byKey(VersePickerSheetKeys.loadFailed), findsOneWidget);
  });
}
