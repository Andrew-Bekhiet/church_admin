import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_note.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_suggestion_chips.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const today = CairoDay(year: 2026, month: 12, day: 26);
  const shared = RuleQuestion(
    text: 'موقف حسّيت فيه بربنا؟',
    answerKind: AnswerKind.text,
    visibility: AnswerVisibility.shared,
    countsInPoints: false,
  );
  const item = RuleItem(
    key: 'q_0a1b2c3d',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'موقف حسّيت فيه بربنا؟',
    question: shared,
  );
  const standing = RuleItem(
    key: 'q_00000001',
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'أكتر آية عجبتك',
    question: RuleQuestion(
      text: 'أكتر آية عجبتك',
      answerKind: AnswerKind.verseText,
      visibility: AnswerVisibility.private,
      countsInPoints: false,
    ),
  );
  const openKey = ValueKey(#open);

  late List<Object?> closedWith;

  Future<void> open(
    WidgetTester tester, {
    RuleItem? editing,
    List<String> suggestions = const [],
    CairoDay from = today,
    Size size = const Size(800, 2400),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    closedWith = [];
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await SpiritualNotebookTestApp.pump(
      tester,
      Builder(
        builder: (context) => TextButton(
          key: openKey,
          onPressed: () async => closedWith.add(
            await switch (editing) {
              final editing? => QuestionSheet.show(
                context,
                entry: HeldRuleEntry(
                  RuleItemByDay({CoreWeekday.sunday: editing}),
                ),
                oldAnswers: switch (editing.question) {
                  final before? => OldAnswersNote(
                    before: before,
                    from: from,
                    today: today,
                  ),
                  null => null,
                },
                suggestions: (onChosen) => QuestionSuggestionChips(
                  suggestions: suggestions,
                  onChosen: onChosen,
                ),
              ),
              null => QuestionSheet.showNew(
                context,
                suggestions: (onChosen) => QuestionSuggestionChips(
                  suggestions: suggestions,
                  onChosen: onChosen,
                ),
              ),
            },
          ),
          child: const Text('افتح'),
        ),
      ),
      brightness: brightness,
    );
    await tester.tapKey(openKey);
  }

  testWidgets('a new question is private, on every day, until he says '
      'otherwise', (tester) async {
    await open(tester);

    await tester.enterText(find.byKey(QuestionSheetKeys.text), ' سؤال ');
    await tester.tapKey(QuestionSheetKeys.submit);

    expect(closedWith, [
      NewQuestionItem(
        const RuleQuestion(
          text: 'سؤال',
          answerKind: AnswerKind.text,
          visibility: AnswerVisibility.private,
          countsInPoints: false,
        ),
        days: WeekdaySet.everyDay.days,
      ),
    ]);
  });

  testWidgets('a suggestion fills the field, and what is picked is sent', (
    tester,
  ) async {
    await open(tester, suggestions: const ['حاجة تشكر ربنا عليها']);

    await tester.tapKey(QuestionSheetKeys.suggestionFor(0));
    // Another would take the place of the words in the field.
    expect(find.byKey(QuestionSheetKeys.suggestionFor(0)), findsNothing);
    await tester.tapKey(QuestionSheetKeys.kindFor(AnswerKind.verseText));
    await tester.tapKey(
      QuestionSheetKeys.visibilityFor(AnswerVisibility.shared),
    );
    await tester.tapKey(QuestionSheetKeys.countsInPoints);
    await tester.tapKey(QuestionSheetKeys.submit);

    expect(
      (closedWith.single! as NewQuestionItem).question,
      const RuleQuestion(
        text: 'حاجة تشكر ربنا عليها',
        answerKind: AnswerKind.verseText,
        visibility: AnswerVisibility.shared,
        countsInPoints: true,
      ),
    );
  });

  testWidgets('no words, or 201 of them, are refused beside the field and '
      '200 are taken', (tester) async {
    await open(tester);

    await tester.tapKey(QuestionSheetKeys.submit);
    expect(find.byKey(QuestionSheetKeys.textError), findsOneWidget);
    await tester.enterText(find.byKey(QuestionSheetKeys.text), '🙏' * 201);
    await tester.tapKey(QuestionSheetKeys.submit);
    expect(find.byKey(QuestionSheetKeys.textError), findsOneWidget);
    expect(closedWith, isEmpty);

    await tester.enterText(find.byKey(QuestionSheetKeys.text), '🙏' * 200);
    await tester.tapKey(QuestionSheetKeys.submit);

    expect(closedWith, hasLength(1));
  });

  testWidgets('making a shared question private from tomorrow says what '
      'becomes of the answers, and sends the question', (tester) async {
    await open(tester, editing: item, from: today.plusDays(1));
    expect(find.byKey(QuestionSheetKeys.oldAnswers), findsNothing);

    await tester.tapKey(
      QuestionSheetKeys.visibilityFor(AnswerVisibility.private),
    );

    expect(
      tester.widget<Text>(find.byKey(QuestionSheetKeys.oldAnswers)).data,
      'الإجابات اللي اتكتبت وهي «بتوصل» هتفضل توصلك. '
      'ومن بكرة الإجابات الجديدة هتبقى خاصة.',
    );
    await tester.tapKey(QuestionSheetKeys.submit);
    expect(closedWith, [
      const SetRuleQuestion(
        item,
        RuleQuestion(
          text: 'موقف حسّيت فيه بربنا؟',
          answerKind: AnswerKind.text,
          visibility: AnswerVisibility.private,
          countsInPoints: false,
        ),
        {CoreWeekday.sunday},
      ),
    ]);
  });

  testWidgets("a standing question's words and kind are not offered", (
    tester,
  ) async {
    await open(tester, editing: standing);

    expect(find.byKey(QuestionSheetKeys.text), findsNothing);
    expect(
      find.byKey(QuestionSheetKeys.kindFor(AnswerKind.text)),
      findsNothing,
    );
  });

  testWidgets('«شيل السؤال» closes with the removal', (tester) async {
    await open(tester, editing: item);

    await tester.tapKey(QuestionSheetKeys.remove);

    expect(closedWith, const [RemoveRuleItem(item)]);
  });

  testWidgets('a tap outside keeps what was typed; the close button leaves', (
    tester,
  ) async {
    await open(tester, size: const Size(800, 3000));

    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.byKey(QuestionSheetKeys.self), findsOneWidget);
    await tester.tapKey(QuestionSheetKeys.close);

    expect(closedWith, [null]);
  });

  testWidgets('the back button asks before dropping what was typed', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byKey(QuestionSheetKeys.text), 'سؤال');
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(ConfirmationDialogKeys.title), findsOneWidget);
    expect(find.byKey(QuestionSheetKeys.self), findsOneWidget);
    expect(closedWith, isEmpty);
  });

  testWidgets('the close button asks before dropping what was typed', (
    tester,
  ) async {
    await open(tester);
    await tester.enterText(find.byKey(QuestionSheetKeys.text), 'سؤال');

    await tester.tapKey(QuestionSheetKeys.close);

    expect(find.byKey(ConfirmationDialogKeys.title), findsOneWidget);
    expect(closedWith, isEmpty);
  });

  for (final brightness in Brightness.values) {
    testWidgets('at 320 wide and large text it fits, reads and can be tapped '
        '(${brightness.name})', (tester) async {
      await open(
        tester,
        editing: item,
        size: const Size(320, 4000),
        textScale: 2,
        brightness: brightness,
      );
      await tester.tapKey(
        QuestionSheetKeys.visibilityFor(AnswerVisibility.private),
      );

      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    });
  }
}
