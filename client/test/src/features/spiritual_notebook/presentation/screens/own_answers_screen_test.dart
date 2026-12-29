import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/own_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_answer_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_answers_empty_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_answers_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_answers_read_notice.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../utils.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/servant_notebook_cubit_fixture.dart';

class MockCoreQuestionsApi extends Mock implements CoreQuestionsApi {}

void main() {
  const john = AnswerVerse(
    book: 'JHN',
    bookName: 'إنجيل يوحنا',
    chapter: 3,
    verse: 16,
  );
  const verse = OwnAnswer(
    day: '2026-12-20',
    itemKey: 'q_00000001',
    questionText: 'إيه أكتر آية أثّرت فيك النهارده؟',
    text: 'طمأنتني',
    visibility: AnswerVisibility.private,
    verse: john,
  );
  const message = OwnAnswer(
    day: '2026-12-02',
    itemKey: 'q_00000002',
    questionText: 'حاسس إن بابا يسوع عايز يقولك إيه؟',
    text: 'متخافش',
    visibility: AnswerVisibility.shared,
  );
  final verseCard = OwnAnswerCardKeys.selfFor('2026-12-20', 'q_00000001');
  final messageCard = OwnAnswerCardKeys.selfFor('2026-12-02', 'q_00000002');

  late MockCoreQuestionsApi api;

  setUp(() {
    api = MockCoreQuestionsApi();
    initGlobalProviderContainer([
      coreQuestionsApiProvider.overrideWithValue(api),
      coreNotebookApiProvider.overrideWithValue(MockCoreNotebookApi()),
    ]);
  });
  tearDown(defaultTearDown);

  void answerWith(List<OwnAnswer> items) => when(
    () => api.getOwnAnswers('profile-1'),
  ).thenAnswer((_) async => OwnAnswersPage(items: items));

  Future<void> pumpScreen(
    WidgetTester tester, {
    ThemeData? theme,
  }) async {
    await SpiritualNotebookTestApp.pump(
      tester,
      OwnAnswersScreen(
        profileId: 'profile-1',
        onOpenQuestion: (_) async {},
      ),
      disableAnimations: true,
      theme: theme,
    );
    await tester.pumpAndSettle();
  }

  group('OwnAnswersScreen', () {
    testWidgets('counts the verses he collected', (tester) async {
      answerWith([verse, message]);

      await pumpScreen(tester);

      expect(
        tester.widget<Text>(find.byKey(OwnAnswersHeaderKeys.versesCount)).data,
        'آية واحدة جمعتها',
      );
    });

    testWidgets('leaves only what God told him under its chip', (tester) async {
      answerWith([verse, message]);
      await pumpScreen(tester);

      await tester.tap(
        find.byKey(OwnAnswersHeaderKeys.filterFor(OwnAnswersFilter.messages)),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(messageCard), findsOneWidget);
      expect(find.byKey(verseCard), findsNothing);
    });

    testWidgets('says so when a search finds nothing', (tester) async {
      answerWith([verse]);
      await pumpScreen(tester);

      await tester.enterText(find.byKey(OwnAnswersHeaderKeys.search), 'زكا');
      await tester.pumpAndSettle();

      expect(find.byKey(OwnAnswersEmptyViewKeys.nothingFound), findsOneWidget);
      expect(find.byKey(verseCard), findsNothing);
    });

    testWidgets('says a chip has nothing under it, not that a search failed', (
      tester,
    ) async {
      answerWith([message]);
      await pumpScreen(tester);

      await tester.tap(
        find.byKey(OwnAnswersHeaderKeys.filterFor(OwnAnswersFilter.verses)),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(OwnAnswersEmptyViewKeys.nothingUnderChip),
        findsOneWidget,
      );
      expect(find.byKey(OwnAnswersEmptyViewKeys.nothingFound), findsNothing);
    });

    for (final (name, error) in const [
      ('a failed load', CoreNetworkException(message: 'offline')),
      ('the feature turned off', CoreFeatureDisabledException(message: '')),
    ]) {
      testWidgets('fits a small phone with large text after $name', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(320, 568)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        when(
          () => api.getOwnAnswers('profile-1'),
        ).thenAnswer((_) async => throw error);

        await pumpScreen(tester, theme: NotebookContrast.appTheme(dark: false));
        await tester.ensureVisible(find.byKey(CoreStatusViewKeys.action));

        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('fits a small phone with large text before his first answer', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 568)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      answerWith(const []);

      await pumpScreen(tester, theme: NotebookContrast.appTheme(dark: false));

      expect(tester.takeException(), isNull);
      expect(
        find.byKey(OwnAnswersEmptyViewKeys.nothingWritten),
        findsOneWidget,
      );
    });

    testWidgets('says when he has not answered anything yet', (tester) async {
      answerWith(const []);

      await pumpScreen(tester);

      expect(
        find.byKey(OwnAnswersEmptyViewKeys.nothingWritten),
        findsOneWidget,
      );
    });

    testWidgets('after the first page fails, reads again on asking', (
      tester,
    ) async {
      when(() => api.getOwnAnswers('profile-1')).thenAnswer(
        (_) async => throw const CoreNetworkException(message: 'offline'),
      );
      await pumpScreen(tester);
      expect(find.byKey(OwnAnswersScreenKeys.loadFailed), findsOneWidget);
      answerWith([message]);

      await tester.tap(find.byKey(CoreStatusViewKeys.action));
      await tester.pumpAndSettle();

      expect(find.byKey(messageCard), findsOneWidget);
    });

    testWidgets('after a later page fails, shows what was read, claims no '
        'count, and reads the rest on asking', (tester) async {
      when(() => api.getOwnAnswers('profile-1')).thenAnswer(
        (_) async => const OwnAnswersPage(items: [verse], nextCursor: 'two'),
      );
      when(
        () => api.getOwnAnswers('profile-1', cursor: 'two'),
      ).thenAnswer(
        (_) async => throw const CoreNetworkException(message: 'offline'),
      );
      await pumpScreen(tester);

      expect(find.byKey(verseCard), findsOneWidget);
      expect(find.byKey(OwnAnswersHeaderKeys.versesCount), findsNothing);
      when(
        () => api.getOwnAnswers('profile-1', cursor: 'two'),
      ).thenAnswer((_) async => const OwnAnswersPage(items: [message]));

      await tester.tap(find.byKey(OwnAnswersReadNoticeKeys.retry));
      await tester.pumpAndSettle();

      expect(find.byKey(messageCard), findsOneWidget);
      expect(find.byKey(OwnAnswersReadNoticeKeys.self), findsNothing);
      expect(find.byKey(OwnAnswersHeaderKeys.versesCount), findsOneWidget);
    });

    testWidgets('reads again when pulled down', (tester) async {
      answerWith([message]);
      await pumpScreen(tester);
      answerWith([verse, message]);

      await tester.drag(find.byKey(messageCard), const Offset(0, 400));
      await tester.pumpAndSettle();

      expect(find.byKey(verseCard), findsOneWidget);
    });

    testWidgets('builds only the cards near the screen', (tester) async {
      answerWith([
        for (int i = 0; i < 300; i++)
          OwnAnswer(
            day: '2026-12-20',
            itemKey: 'q_$i',
            questionText: 'سؤال',
            text: 'إجابة',
            visibility: AnswerVisibility.private,
          ),
      ]);

      await pumpScreen(tester);

      expect(
        find.byKey(OwnAnswerCardKeys.selfFor('2026-12-20', 'q_299')),
        findsNothing,
      );
    });

    for (final dark in [false, true]) {
      testWidgets('stays readable and whole on a narrow phone with large '
          'text, ${dark ? 'dark' : 'light'}', (tester) async {
        tester.view
          ..physicalSize = const Size(320, 2400)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        answerWith([verse, message]);

        await pumpScreen(tester, theme: NotebookContrast.appTheme(dark: dark));

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
    }

    testWidgets('tells a screen reader that a card opens', (tester) async {
      final semantics = tester.ensureSemantics();
      answerWith([message]);

      await pumpScreen(tester);

      expect(
        tester.getSemantics(find.byKey(messageCard)),
        isSemantics(isButton: true, hasTapAction: true),
      );
      semantics.dispose();
    });
  });
}
