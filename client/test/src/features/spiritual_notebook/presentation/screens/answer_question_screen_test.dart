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
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/stored_answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/answer_question_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/verse_picker_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/answer_question_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/answer_verse_chip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/bible_book_picker.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:clock/clock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../contrast_ratio.dart';
import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  late ProviderContainer container;
  const seen = SeenQuestion(
    text: 'موقف حسّيت فيه بربنا؟',
    visibility: AnswerVisibility.shared,
  );
  final noon = Clock.fixed(DateTime.utc(2026, 12, 22, 10));
  const day = '2026-12-22';
  const id = AnswerDraftId(
    profileId: 'profile-1',
    day: day,
    itemKey: 'q_0a1b2c3d',
  );
  const answerPath = '/v1/profiles/profile-1/days/$day/answers/q_0a1b2c3d';
  const followersPath = '/v1/profiles/profile-1/followers';
  const booksPath = '/v1/bible/books';

  QuestionToAnswer questionOf({
    AnswerVisibility visibility = AnswerVisibility.shared,
    AnswerKind kind = AnswerKind.text,
  }) => QuestionToAnswer(
    day: day,
    itemKey: 'q_0a1b2c3d',
    seen: SeenQuestion(text: 'موقف حسّيت فيه بربنا؟', visibility: visibility),
    answerKind: kind,
    isEditable: true,
  );

  Map<String, Object?> follower(String name, List<String> permissions) => {
    'name': name,
    'role': 'follower',
    'permissions': permissions,
  };

  late FakeCoreServer server;
  late int savedCalls;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    savedCalls = 0;
    server = FakeCoreServer()
      ..reply(followersPath, [
        FakeCoreReply(200, {
          'items': [
            follower('مينا', ['view']),
            follower('فادي', ['set_rule']),
            follower('أبونا أنطونيوس', ['view']),
          ],
        }),
      ])
      ..reply(booksPath, [
        const FakeCoreReply(200, {
          'items': [
            {'code': 'JHN', 'name': 'يوحنا', 'chapters': 21},
          ],
        }),
      ]);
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
    ]);
  });

  tearDown(defaultTearDown);

  Future<void> pump(
    WidgetTester tester,
    QuestionToAnswer question, {
    ThemeData? theme,
  }) async {
    await withClock(noon, () async {
      await SpiritualNotebookTestApp.pump(
        tester,
        AnswerQuestionScreen(
          profileId: 'profile-1',
          question: question,
          onSaved: (_) => savedCalls++,
        ),
        theme: theme,
      );
      await tester.pumpAndSettle();
    });
  }

  Future<void> type(WidgetTester tester, String text) async {
    await withClock(noon, () async {
      await tester.enterText(find.byKey(AnswerQuestionScreenKeys.text), text);
      await tester.pumpAndSettle();
    });
  }

  String textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data ?? '';

  String typed(WidgetTester tester) =>
      tester
          .widget<TextField>(find.byKey(AnswerQuestionScreenKeys.text))
          .controller
          ?.text ??
      '';

  testWidgets('says who reads a shared answer before he writes', (
    tester,
  ) async {
    await pump(tester, questionOf());

    expect(
      textOf(tester, AnswerQuestionHeaderKeys.readers),
      'بتوصل لخدامك، مينا وأبونا أنطونيوس هيقروها',
    );
  });

  testWidgets('tells him that he added a question of his own', (tester) async {
    await pump(
      tester,
      QuestionToAnswer(
        day: day,
        itemKey: 'q_0a1b2c3d',
        seen: seen,
        answerKind: AnswerKind.text,
        isEditable: true,
        source: ItemSource.fromJson(const {'kind': 'own'}),
      ),
    );

    expect(
      textOf(tester, AnswerQuestionHeaderKeys.readers),
      startsWith('ضفته لنفسك، '),
    );
  });

  testWidgets('says a private answer is read by nobody else', (tester) async {
    await pump(tester, questionOf(visibility: AnswerVisibility.private));

    expect(
      textOf(tester, AnswerQuestionHeaderKeys.readers),
      'خاصة، محدش بيقراها غيرك',
    );
  });

  testWidgets('does not say nobody reads it while the names did not come', (
    tester,
  ) async {
    server.reply(followersPath, [const FakeCoreReply.offline()]);

    await pump(tester, questionOf());

    expect(
      textOf(tester, AnswerQuestionHeaderKeys.readers),
      'بتوصل لخدامك، ومعرفناش نجيب أساميهم دلوقتي',
    );
    expect(
      find.byKey(AnswerQuestionHeaderKeys.retryReaders),
      findsOneWidget,
    );
  });

  testWidgets('keeps his words on screen and does not close on a failure', (
    tester,
  ) async {
    server.reply(answerPath, [const FakeCoreReply.offline()]);
    await pump(tester, questionOf());
    await type(tester, 'في القداس');

    await tester.tapKey(RuleSaveBarKeys.save);

    expect(
      textOf(tester, RuleSaveBarKeys.error),
      startsWith('الإجابة ما اتحفظتش'),
    );
    expect(typed(tester), 'في القداس');
    expect(savedCalls, 0);
  });

  testWidgets('closes once the answer is held', (tester) async {
    server.reply(answerPath, [
      const FakeCoreReply(200, {
        'day': day,
        'items': [
          {
            'key': 'q_0a1b2c3d',
            'type': 'check',
            'target': 1,
            'value': 1,
            'answer': {'text': 'في القداس', 'visibility': 'shared'},
          },
        ],
      }),
    ]);
    await pump(tester, questionOf());
    await type(tester, 'في القداس');

    await tester.tapKey(RuleSaveBarKeys.save);

    expect(savedCalls, 1);
  });

  testWidgets('says why an empty answer is not saved', (tester) async {
    await pump(tester, questionOf());

    await tester.tapKey(RuleSaveBarKeys.save);

    expect(
      textOf(tester, AnswerQuestionScreenKeys.textError),
      'اكتب إجابتك الأول',
    );
    expect(server.requestsTo(answerPath), isEmpty);
  });

  testWidgets('brings back words left on the phone', (tester) async {
    await AnswerDraftStore(
      loggingService: container.read(loggingServiceProvider),
    ).write(
      id,
      const StoredAnswerDraft(
        seen: seen,
        draft: AnswerDraft(
          text: 'نص من امبارح',
          verse: AnswerVerse(
            book: 'JHN',
            bookName: 'يوحنا',
            chapter: 3,
            verse: 16,
          ),
        ),
      ),
    );

    await pump(tester, questionOf());

    expect(typed(tester), 'نص من امبارح');
    final kept = await withClock(
      noon,
      () async => (await AnswerDraftStore(
        loggingService: container.read(loggingServiceProvider),
      ).read(id))?.draft,
    );
    expect(kept?.text, 'نص من امبارح');
    expect(kept?.verse?.verse, 16);
  });

  testWidgets('asks before leaving words that are not saved', (tester) async {
    await pump(tester, questionOf());
    await type(tester, 'في القداس');

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
  });

  testWidgets('offers a verse only for a question that takes one', (
    tester,
  ) async {
    await pump(tester, questionOf());

    expect(find.byKey(AnswerQuestionScreenKeys.verse), findsNothing);
  });

  testWidgets('picks a verse by its book and numbers in either digits', (
    tester,
  ) async {
    await pump(tester, questionOf(kind: AnswerKind.verseText));
    await tester.tapKey(AnswerQuestionScreenKeys.verse);
    await tester.tapKey(BibleBookPickerKeys.bookFor('JHN'));
    Future<void> enter(Key field, String text) =>
        tester.enterText(find.byKey(field), text);

    await enter(VersePickerSheetKeys.chapter, '22');
    await enter(VersePickerSheetKeys.verse, '16');
    await tester.tapKey(VersePickerSheetKeys.done);

    expect(
      textOf(tester, VersePickerSheetKeys.error),
      'الأصحاح من ١ لـ ٢١',
    );

    await enter(VersePickerSheetKeys.chapter, '٣');
    await tester.tapKey(VersePickerSheetKeys.done);

    expect(find.byKey(VersePickerSheetKeys.done), findsNothing);
    expect(textOf(tester, AnswerVerseChipKeys.label), contains('يوحنا'));
  });

  testWidgets('keeps the button reachable on a small phone with big text', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(320, 568)
      ..devicePixelRatio = 1
      ..viewInsets = const FakeViewPadding(bottom: 260);
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pump(tester, questionOf(kind: AnswerKind.verseText));
    await tester.dragUntilVisible(
      find.byKey(AnswerQuestionScreenKeys.text),
      find.byKey(AnswerQuestionScreenKeys.list),
      const Offset(0, -100),
    );
    await type(tester, 'سطر\n' * 20);

    expect(tester.takeException(), isNull);
    expect(
      tester.getBottomLeft(find.byKey(RuleSaveBarKeys.save)).dy,
      lessThanOrEqualTo(568 - 260),
    );
  });
  for (final dark in [false, true]) {
    testWidgets('is readable in the ${dark ? 'dark' : 'light'} theme', (
      tester,
    ) async {
      await AnswerDraftStore(
        loggingService: container.read(loggingServiceProvider),
      ).write(
        id,
        const StoredAnswerDraft(
          seen: seen,
          draft: AnswerDraft(text: 'كلامي'),
          base: AnswerDraft(text: 'قديم'),
        ),
      );
      server.reply(followersPath, [const FakeCoreReply.offline()]);

      await pump(
        tester,
        questionOf(kind: AnswerKind.verseText),
        theme: NotebookContrast.appTheme(dark: dark),
      );
      await tester.enterText(find.byKey(AnswerQuestionScreenKeys.text), '');
      await tester.tapKey(RuleSaveBarKeys.save);

      for (final finder in [
        find.byKey(AnswerQuestionHeaderKeys.question),
        find.byKey(AnswerQuestionHeaderKeys.readers),
        find.byKey(AnswerQuestionHeaderKeys.retryFollowersLabel),
        find.byKey(AnswerQuestionScreenKeys.textError),
      ]) {
        expect(
          NotebookContrast.textColorOf(tester, finder).contrastAgainst(
            NotebookContrast.surfaceUnder(tester, finder),
          ),
          greaterThanOrEqualTo(4.5),
          reason: '$finder',
        );
      }
    });
  }
}
