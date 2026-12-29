import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/day_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_day_questions.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_day_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_water_today.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const water = <String, dynamic>{
    'key': 'prayer_prime',
    'type': 'check',
    'target': 1,
    'value': 1,
    'core': true,
  };
  const question = <String, dynamic>{
    'key': 'q_0a1b2c3d',
    'type': 'check',
    'target': 1,
    'value': 0,
    'title': 'موقف حسّيت فيه بربنا؟',
    'question': {
      'text': 'موقف حسّيت فيه بربنا؟',
      'answer_kind': 'text',
      'visibility': 'shared',
    },
  };
  const second = <String, dynamic>{
    'key': 'q_0a1b2c3e',
    'type': 'check',
    'target': 1,
    'value': 0,
    'question': {
      'text': 'شكرت ربنا على إيه؟',
      'answer_kind': 'text',
      'visibility': 'private',
    },
    'source': {'kind': 'own'},
  };
  final answered = <String, dynamic>{
    ...question,
    'value': 1,
    'answer': {
      'text': 'في القداس',
      'visibility': 'private',
      'question_text': 'إمتى حسّيت بربنا؟',
    },
  };
  final first = find.byKey(ServantDayQuestionsKeys.cardFor('q_0a1b2c3d'));
  final other = find.byKey(ServantDayQuestionsKeys.cardFor('q_0a1b2c3e'));

  late List<String> opened;
  late List<String> marked;

  Finder within(Finder card, Key key) =>
      find.descendant(of: card, matching: find.byKey(key));

  String? textIn(WidgetTester tester, Finder card, Key key) =>
      tester.widget<Text>(within(card, key)).data;

  DayView dayOf(List<Map<String, dynamic>> items, {bool editable = true}) =>
      DayView.fromJson({
        'day': '2026-12-01',
        'editable': editable,
        'items': items,
      });

  Future<void> pump(
    WidgetTester tester,
    List<Map<String, dynamic>> items, {
    String dayName = 'النهارده',
    bool answersQuestions = true,
    bool editable = true,
  }) {
    opened = [];
    marked = [];
    tester.view
      ..physicalSize = const Size(400, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    return SpiritualNotebookTestApp.pump(
      tester,
      SingleChildScrollView(
        child: ServantNotebookDaySection(
          dayView: dayOf(items, editable: editable),
          dayName: dayName,
          onMarkItem: (key, _) => marked.add(key),
          onRecordCommunion: () {},
          onOpenQuestion: answersQuestions
              ? (item) => opened.add(item.key)
              : null,
        ),
      ),
      disableAnimations: true,
    );
  }

  group('«سؤال النهارده»', () {
    testWidgets('opens the question that was tapped and marks nothing', (
      tester,
    ) async {
      await pump(tester, [question, second]);

      await tester.tap(within(other, DayQuestionCardKeys.open));

      expect(opened, ['q_0a1b2c3e']);
      expect(marked, isEmpty);
    });

    testWidgets('are called by the name of the day shown', (tester) async {
      await pump(tester, [question], dayName: 'امبارح');

      expect(
        tester.textIn(find.byKey(ServantDayQuestionsKeys.title)),
        'سؤال امبارح',
      );
    });

    testWidgets('says who reads each and nothing of one he added himself', (
      tester,
    ) async {
      await pump(tester, [question, second]);

      expect(
        textIn(tester, first, DayQuestionCardKeys.visibility),
        'بتوصل لخدامك',
      );
      expect(
        textIn(tester, other, DayQuestionCardKeys.visibility),
        'خاصة',
      );
    });

    testWidgets('keeps an answer under the wording and the promise it was '
        'written with', (tester) async {
      await pump(tester, [answered]);

      expect(
        textIn(tester, first, DayQuestionCardKeys.question),
        'إمتى حسّيت بربنا؟',
      );
      expect(textIn(tester, first, DayQuestionCardKeys.visibility), 'خاصة');
      expect(textIn(tester, first, DayQuestionCardKeys.answer), 'في القداس');
    });

    testWidgets('on a closed day shows an answer that does not open', (
      tester,
    ) async {
      await pump(tester, [answered], editable: false);

      await tester.tap(within(first, DayQuestionCardKeys.answer));

      expect(opened, isEmpty);
    });

    testWidgets('on a closed day offers nothing to write', (tester) async {
      await pump(tester, [question], editable: false);

      expect(first, findsOneWidget);
      expect(find.byKey(DayQuestionCardKeys.open), findsNothing);
    });

    testWidgets('answered without words is not asked again', (tester) async {
      await pump(tester, [
        {...question, 'value': 1},
      ]);

      expect(find.byKey(DayQuestionCardKeys.withheld), findsOneWidget);
      expect(find.byKey(DayQuestionCardKeys.open), findsNothing);
    });

    List<bool> drops(WidgetTester tester) => [
      for (final drop
          in tester
              .widget<ServantWaterToday>(
                find.byKey(ServantNotebookDaySectionKeys.water),
              )
              .drops)
        drop.done,
    ];

    testWidgets('left unanswered leaves the water as it is', (tester) async {
      await pump(tester, [water, question]);

      expect(drops(tester), [true]);
      expect(find.byKey(ServantNotebookDaySectionKeys.prayers), findsNothing);
    });

    testWidgets('is neither shown nor ticked while questions are off', (
      tester,
    ) async {
      await pump(tester, [water, question], answersQuestions: false);

      expect(first, findsNothing);
      expect(drops(tester), [true]);
      expect(find.byKey(ServantNotebookDaySectionKeys.prayers), findsNothing);
    });

    testWidgets('opens from the notebook', (tester) async {
      final asked = <String>[];
      final day = dayOf([question]);
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantNotebookContent(
          state: ServantNotebookLoaded(
            selectedDay: day.day,
            dayView: day,
            weekDays: const [],
            today: const CairoDay(year: 2026, month: 12, day: 1),
          ),
          tree: const TreeInput(
            stage: TreeStage.young,
            thirst: Thirst.watered,
          ),
          levelName: 'المستوى التاني',
          onLoadDay: (_) async {},
          onMarkItem: (_, _) {},
          onRecordSacrament: (_) {},
          onOpenQuestion: (item) => asked.add(item.key),
        ),
        disableAnimations: true,
      );
      await tester.scrollUntilVisible(
        find.byKey(DayQuestionCardKeys.open),
        200,
      );

      await tester.tap(find.byKey(DayQuestionCardKeys.open));

      expect(asked, ['q_0a1b2c3d']);
    });
  });
}
