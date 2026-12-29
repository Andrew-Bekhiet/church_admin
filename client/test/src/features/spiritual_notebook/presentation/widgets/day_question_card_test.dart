import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/day_question_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const answer = DayAnswer(
    text: 'في القداس\nوأنا راجع',
    verse: AnswerVerse(book: 'JHN', bookName: 'يوحنا', chapter: 3, verse: 16),
    visibility: AnswerVisibility.shared,
  );

  late int opened;

  Future<void> pump(
    WidgetTester tester, {
    DayAnswerState state = const Unanswered(),
    AnswerVisibility visibility = AnswerVisibility.shared,
    bool canOpen = true,
    bool isWaiting = false,
    ThemeData? theme,
  }) {
    opened = 0;

    return SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: DayQuestionCard(
          question: 'موقف حسّيت فيه بربنا؟',
          visibility: visibility,
          askedBy: 'من أبونا',
          answerState: state,
          isWaiting: isWaiting,
          onOpen: canOpen ? () => opened++ : null,
        ),
      ),
      theme: theme,
    );
  }

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  group('DayQuestionCard', () {
    testWidgets('says what is asked, who asked and who reads the answer', (
      tester,
    ) async {
      await pump(tester);

      expect(
        textOf(tester, DayQuestionCardKeys.question),
        'موقف حسّيت فيه بربنا؟',
      );
      expect(
        textOf(tester, DayQuestionCardKeys.visibility),
        'من أبونا، بتوصل لخدامك',
      );
    });

    testWidgets('with no answer offers to write one', (tester) async {
      await pump(tester);

      await tester.tapKey(DayQuestionCardKeys.open);

      expect(opened, 1);
      expect(find.byKey(DayQuestionCardKeys.answer), findsNothing);
    });

    testWidgets('keeps an answer to its first line, with its verse under it', (
      tester,
    ) async {
      await pump(tester, state: const Answered(answer));

      expect(
        tester.widget<Text>(find.byKey(DayQuestionCardKeys.answer)).maxLines,
        1,
      );
      expect(textOf(tester, DayQuestionCardKeys.verse), 'يوحنا ٣: ١٦');
      expect(find.byKey(DayQuestionCardKeys.open), findsNothing);
    });

    testWidgets('opens an answered question when tapped', (tester) async {
      await pump(tester, state: const Answered(answer));

      await tester.tapKey(DayQuestionCardKeys.answer);

      expect(opened, 1);
    });

    testWidgets('answered without words says so and offers nothing to write', (
      tester,
    ) async {
      await pump(tester, state: const AnswerWithheld());

      expect(find.byKey(DayQuestionCardKeys.withheld), findsOneWidget);
      expect(find.byKey(DayQuestionCardKeys.open), findsNothing);
    });

    testWidgets('answered without words does not open, nor call it private', (
      tester,
    ) async {
      await pump(
        tester,
        state: const AnswerWithheld(),
        visibility: AnswerVisibility.private,
      );

      await tester.tapKey(DayQuestionCardKeys.question);

      expect(opened, 0);
      expect(textOf(tester, DayQuestionCardKeys.visibility), 'من أبونا');
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('with nothing to open has nothing to write with', (
      tester,
    ) async {
      await pump(tester, canOpen: false);

      expect(find.byKey(DayQuestionCardKeys.open), findsNothing);
    });

    const states = [
      (
        name: 'unanswered',
        state: Unanswered(),
        isWaiting: false,
        keys: [
          DayQuestionCardKeys.question,
          DayQuestionCardKeys.visibility,
        ],
        canWrite: true,
      ),
      (
        name: 'answered',
        state: Answered(answer),
        isWaiting: false,
        keys: [
          DayQuestionCardKeys.question,
          DayQuestionCardKeys.visibility,
          DayQuestionCardKeys.answer,
          DayQuestionCardKeys.verse,
        ],
        canWrite: false,
      ),
      (
        name: 'withheld',
        state: AnswerWithheld(),
        isWaiting: false,
        keys: [
          DayQuestionCardKeys.question,
          DayQuestionCardKeys.visibility,
          DayQuestionCardKeys.withheld,
        ],
        canWrite: false,
      ),
      (
        name: 'waiting',
        state: Answered(answer),
        isWaiting: true,
        keys: [
          DayQuestionCardKeys.question,
          DayQuestionCardKeys.visibility,
          DayQuestionCardKeys.answer,
          DayQuestionCardKeys.verse,
          DayQuestionCardKeys.waiting,
        ],
        canWrite: true,
      ),
    ];

    for (final dark in [false, true]) {
      for (final state in states) {
        final what = '${state.name}, ${dark ? 'dark' : 'light'}';

        testWidgets('fits a 320 dp phone with text twice as big ($what)', (
          tester,
        ) async {
          tester.view
            ..physicalSize = const Size(320, 640)
            ..devicePixelRatio = 1;
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.view.reset);
          addTearDown(
            tester.platformDispatcher.clearTextScaleFactorTestValue,
          );

          await pump(
            tester,
            state: state.state,
            isWaiting: state.isWaiting,
            theme: NotebookContrast.appTheme(dark: dark),
          );

          expect(tester.takeException(), isNull);
          if (state.canWrite) {
            expect(
              tester.getSize(find.byKey(DayQuestionCardKeys.open)).height,
              greaterThanOrEqualTo(48),
            );
          }
        });

        testWidgets('is readable ($what)', (tester) async {
          await pump(
            tester,
            state: state.state,
            isWaiting: state.isWaiting,
            theme: NotebookContrast.appTheme(dark: dark),
          );

          final shown = [
            for (final key in state.keys) find.byKey(key),
            if (state.canWrite)
              find.descendant(
                of: find.byKey(DayQuestionCardKeys.open),
                matching: find.byType(Text),
              ),
          ];

          for (final text in shown) {
            expect(
              NotebookContrast.textColorOf(tester, text).contrastAgainst(
                NotebookContrast.surfaceUnder(tester, text),
              ),
              greaterThanOrEqualTo(4.5),
              reason: '$text',
            );
          }
        });
      }
    }
  });
}
