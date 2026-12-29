import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_questions_changes.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/standing_questions_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/old_answers_notes.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/standing_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/weekday_chips.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/written_question_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const path = '/v1/rule-questions';
  const verse = 'q_00000001';
  const message = 'q_00000002';
  const catalog = FakeCoreReply(200, {
    'items': [
      {'key': verse, 'text': 'أكتر آية عجبتك', 'answer_kind': 'verse_text'},
      {'key': message, 'text': 'ربنا عايز يقولك إيه؟'},
    ],
    'suggestions': ['حاجة تشكر ربنا عليها'],
  });
  const held = RuleItem(
    key: message,
    type: CoreItemType.check,
    target: 1,
    core: false,
    title: 'ربنا عايز يقولك إيه؟',
    question: RuleQuestion(
      text: 'ربنا عايز يقولك إيه؟',
      answerKind: AnswerKind.text,
      visibility: AnswerVisibility.shared,
      countsInPoints: true,
    ),
  );
  final none = RuleWeek.of(const []);
  final week = none.withEdit(const SetRuleItem(held, {CoreWeekday.sunday}));

  late FakeCoreServer server;
  late List<StandingQuestionsChanges> done;

  setUp(() => server = FakeCoreServer()..reply(path, const [catalog]));

  tearDown(defaultTearDown);

  Future<void> pump(
    WidgetTester tester, {
    RuleWeek? rule,
    List<HeldRuleEntry> locked = const [],
    Size size = const Size(800, 2400),
    double textScale = 1,
    Brightness brightness = Brightness.light,
  }) async {
    done = [];
    initGlobalProviderContainer([
      coreQuestionsApiProvider.overrideWithValue(
        CoreQuestionsApi(http: server.httpClient),
      ),
    ]);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await SpiritualNotebookTestApp.pump(
      tester,
      StandingQuestionsScreen(
        saved: rule ?? none,
        week: rule ?? none,
        locked: locked,
        oldAnswers: OldAnswersNotes(
          weekBeforeChange: RuleWeek.of(const []),
          from: const CairoDay(year: 2026, month: 12, day: 10),
          today: const CairoDay(year: 2026, month: 12, day: 10),
        ),
        onDone: done.add,
      ),
      brightness: brightness,
    );
    await tester.pumpAndSettle();
  }

  SwitchListTile toggle(WidgetTester tester, String key) => tester.widget(
    find.byKey(StandingQuestionCardKeys.toggleFor(key)),
  );

  Finder dayOf(String question, CoreWeekday day) => find.descendant(
    of: find.byKey(StandingQuestionCardKeys.selfFor(question)),
    matching: find.byKey(WeekdayChipsKeys.dayFor(day)),
  );

  testWidgets('one switched on, shared and counted is handed back so', (
    tester,
  ) async {
    await pump(tester);

    await tester.tapKey(StandingQuestionCardKeys.toggleFor(verse));
    await tester.tapKey(StandingQuestionCardKeys.visibilityFor(verse));
    await tester.tapKey(StandingQuestionCardKeys.countsFor(verse));
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(StandingQuestionCardKeys.visibilityFor(verse)),
          )
          .value,
      isTrue,
    );
    await tester.tapKey(StandingQuestionsScreenKeys.done);

    final edit = done.single.edits.single;
    expect(edit.item.key, verse);
    expect(
      edit,
      SetRuleQuestion(
        edit.item,
        const RuleQuestion(
          text: 'أكتر آية عجبتك',
          answerKind: AnswerKind.verseText,
          visibility: AnswerVisibility.shared,
          countsInPoints: true,
        ),
        WeekdaySet.everyDay.days,
      ),
    );
  });

  testWidgets("a class's question is shown as such and not switched", (
    tester,
  ) async {
    await pump(
      tester,
      locked: [
        HeldRuleEntry(
          RuleItemByDay({
            CoreWeekday.sunday: held.copyWith(
              source: const ItemSource(
                kind: RuleSource.cohort,
                cohortName: 'فصل رابعة',
              ),
            ),
          }),
        ),
      ],
    );

    expect(toggle(tester, message).onChanged, isNull);
    expect(toggle(tester, message).value, isTrue);
    expect(
      tester
          .widget<Text>(
            find.byKey(StandingQuestionCardKeys.lockedNoteFor(message)),
          )
          .data,
      endsWith('بيتغير من هناك'),
    );
    expect(
      find.byKey(StandingQuestionCardKeys.visibilityFor(message)),
      findsNothing,
    );
  });

  testWidgets('with no day left it says so and «تمام» waits', (tester) async {
    await pump(tester, rule: week);

    await tester.tap(dayOf(message, CoreWeekday.sunday));
    await tester.pumpAndSettle();
    await tester.tapKey(StandingQuestionsScreenKeys.done);

    expect(find.byKey(WeekdayChipsKeys.error), findsOneWidget);
    expect(done, isEmpty);

    await tester.tap(dayOf(message, CoreWeekday.sunday));
    await tester.pumpAndSettle();
    await tester.tapKey(StandingQuestionsScreenKeys.done);

    expect(done.single.isEmpty, isTrue);
  });

  testWidgets('back after the last day is taken off asks before leaving', (
    tester,
  ) async {
    await pump(tester, rule: week);
    await tester.tap(dayOf(message, CoreWeekday.sunday));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
  });

  testWidgets('a question of his own is listed, can be taken off, and is '
      'handed back', (tester) async {
    await pump(tester);
    Future<void> write() async {
      await tester.tapKey(StandingQuestionsScreenKeys.writeOwn);
      await tester.tapKey(QuestionSheetKeys.suggestionFor(0));
      await tester.tapKey(QuestionSheetKeys.submit);
    }

    await write();
    await tester.tapKey(WrittenQuestionCardKeys.removeFor(0));
    expect(
      find.byKey(WrittenQuestionCardKeys.textFor(0)),
      findsNothing,
    );

    await write();
    await tester.tapKey(StandingQuestionsScreenKeys.done);

    expect(done.single.written.single.question.text, 'حاجة تشكر ربنا عليها');
  });

  testWidgets('two taps on the close of a written question take only that '
      'one off', (tester) async {
    await pump(tester);
    for (var index = 0; index < 2; index++) {
      await tester.tapKey(StandingQuestionsScreenKeys.writeOwn);
      await tester.tapKey(QuestionSheetKeys.suggestionFor(0));
      await tester.tapKey(QuestionSheetKeys.submit);
    }
    final close = find.byKey(WrittenQuestionCardKeys.removeFor(0));
    await tester.ensureVisible(close);
    await tester.pumpAndSettle();

    await tester.tap(close);
    await tester.tap(close);
    await tester.pumpAndSettle();
    await tester.tapKey(StandingQuestionsScreenKeys.done);

    expect(done.single.written, hasLength(1));
  });

  testWidgets('a catalogue that did not load is asked for again', (
    tester,
  ) async {
    server.reply(path, [FakeCoreReply.error(500, 'internal'), catalog]);
    await pump(tester, rule: week);
    expect(
      find.byKey(StandingQuestionsScreenKeys.loadFailed),
      findsOneWidget,
    );

    await tester.tap(find.byKey(CoreStatusViewKeys.action));
    await tester.pumpAndSettle();

    expect(toggle(tester, message).value, isTrue);
  });

  testWidgets('an empty catalogue says there is none', (tester) async {
    server.reply(path, const [
      FakeCoreReply(200, {'items': <Object>[], 'suggestions': <Object>[]}),
    ]);
    await pump(tester);

    expect(find.byKey(StandingQuestionsScreenKeys.noneOffered), findsOneWidget);
  });

  for (final brightness in Brightness.values) {
    testWidgets('at 320 wide and large text it fits, reads and can be tapped '
        '(${brightness.name})', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(
        tester,
        rule: week,
        size: const Size(320, 3000),
        textScale: 2,
        brightness: brightness,
      );

      expect(tester.takeException(), isNull);
      expect(
        tester.getSemantics(
          find.byKey(StandingQuestionCardKeys.toggleFor(message)),
        ),
        isSemantics(label: 'ربنا عايز يقولك إيه؟', isToggled: true),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      semantics.dispose();
    });
  }
}
