import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/group_rule_editor_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/standing_questions_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_settings_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/standing_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/weekday_chips.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/standing_questions_routing_harness.dart';
import '../../support/tap_key.dart';

void main() {
  const rulePath = '/v1/cohorts/cohort-1/rules/rule-1';
  const prime = RuleItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    core: true,
  );
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));
  GroupRule rule({
    String startsOn = '2026-12-01',
    Json? next,
    List<Json>? items,
  }) => GroupRule.fromJson({
    'id': 'rule-1',
    'cohort_id': 'cohort-1',
    'cohort_name': 'فصل رابعة',
    'audiences': ['members'],
    'mode': 'add',
    'starts_on': startsOn,
    'ends_on': null,
    'can_edit': true,
    'reaches': 28,
    'current': {
      'effective_date': startsOn,
      'weekdays': [
        StandingQuestionsRoutingHarness.sunday(
          items ?? [StandingQuestionsRoutingHarness.asked(verseQuestion)],
        ),
      ],
    },
    'next': next,
  });

  late StandingQuestionsRoutingHarness harness;

  setUp(() => harness = StandingQuestionsRoutingHarness());

  tearDown(defaultTearDown);

  final done = find.byKey(StandingQuestionsScreenKeys.done);
  Finder card(String key) => find.byKey(RuleQuestionCardKeys.selfFor(key));

  Future<void> openGroupEditor(WidgetTester tester, GroupRule opened) async {
    harness.server.reply(rulePath, [FakeCoreReply.error(500, 'internal')]);
    await harness.app.pump(tester);
    await harness.app.open(
      tester,
      GroupRuleEditorRoute(
        cohort: standingQuestionsCohort,
        offered: const [prime],
        rule: opened,
      ),
    );
  }

  testWidgets('a removed saved question of a class says so, and switched on '
      'from the link comes back as saved', (tester) async {
    await withClock(noon, () async {
      await openGroupEditor(tester, rule());
      final removed = find.byKey(
        RuleQuestionListKeys.removedFor(verseQuestion),
      );
      expect(removed, findsNothing);

      await tester.removeQuestion(harness.app, verseQuestion);
      expect(removed, findsOneWidget);
      await tester.openStandingQuestions(harness.app);
      await tester.switchAndClose(harness.app, verseQuestion);
      expect(removed, findsNothing);
      await tester.tapKey(RuleSaveBarKeys.save);
      await tester.tapKey(ConfirmationDialogKeys.confirmButton);
      await harness.app.settle(tester);

      expect(harness.sentOnSunday(rulePath).single['question'], {
        'visibility': 'private',
        'counts_in_points': true,
      });
    });
  });

  testWidgets('a standing question switched on from the link is saved without '
      'its words', (tester) async {
    await withClock(noon, () async {
      await openGroupEditor(
        tester,
        rule(items: [StandingQuestionsRoutingHarness.asked(verseQuestion)]),
      );
      await tester.openStandingQuestions(harness.app);
      await tester.switchAndClose(harness.app, messageQuestion);
      await tester.tapKey(RuleSaveBarKeys.save);
      await tester.tapKey(ConfirmationDialogKeys.confirmButton);
      await harness.app.settle(tester);

      final added = harness
          .sentOnSunday(
            rulePath,
          )
          .singleWhere((item) => item['key'] == messageQuestion);
      expect(added['question'], {
        'visibility': 'private',
        'counts_in_points': false,
      });
    });
  });

  testWidgets('a question that was never saved and is taken out is not '
      'listed', (tester) async {
    await withClock(noon, () async {
      await openGroupEditor(tester, rule());
      await tester.openStandingQuestions(harness.app);
      await tester.switchAndClose(harness.app, messageQuestion);
      expect(card(messageQuestion), findsOneWidget);

      await tester.removeQuestion(harness.app, messageQuestion);

      expect(card(messageQuestion), findsNothing);
      expect(card(verseQuestion), findsOneWidget);
    });
  });

  testWidgets('a removed saved question switched on from the link after the '
      'kind changes comes back as saved', (tester) async {
    await withClock(noon, () async {
      await openGroupEditor(
        tester,
        rule(
          items: [
            StandingQuestionsRoutingHarness.asked(
              verseQuestion,
              visibility: 'shared',
            ),
          ],
        ),
      );
      await tester.removeQuestion(harness.app, verseQuestion);
      await tester.tapKey(GroupRuleSettingsCardKeys.change);
      await tester.tapKey(
        GroupRuleSettingsSheetKeys.modeFor(GroupRuleMode.replace),
      );
      await tester.tapKey(GroupRuleSettingsSheetKeys.done);
      await harness.app.settle(tester);

      await tester.openStandingQuestions(harness.app);
      await tester.switchAndClose(harness.app, verseQuestion);
      await tester.tapKey(RuleSaveBarKeys.save);
      await tester.tapKey(ConfirmationDialogKeys.confirmButton);
      await harness.app.settle(tester);

      final back = harness
          .sentOnSunday(rulePath)
          .singleWhere((item) => item['key'] == verseQuestion);
      expect(back['question'], {
        'visibility': 'shared',
        'counts_in_points': true,
      });
    });
  });

  testWidgets('a removed question stays listed after the kind changes', (
    tester,
  ) async {
    await withClock(noon, () async {
      await openGroupEditor(tester, rule());
      await tester.removeQuestion(harness.app, verseQuestion);

      await tester.tapKey(GroupRuleSettingsCardKeys.change);
      await tester.tapKey(
        GroupRuleSettingsSheetKeys.modeFor(GroupRuleMode.replace),
      );
      await tester.tapKey(GroupRuleSettingsSheetKeys.done);
      await harness.app.settle(tester);

      expect(
        find.byKey(RuleQuestionListKeys.removedFor(verseQuestion)),
        findsOneWidget,
      );
    });
  });

  testWidgets(
    'the link of a class tapped twice in one frame opens one screen',
    (
      tester,
    ) async {
      await withClock(noon, () async {
        await openGroupEditor(tester, rule());

        await tester.tapTwiceInOneFrame(
          harness.app,
          RuleSectionsViewKeys.standingQuestions,
        );
        await tester.tapKey(StandingQuestionsScreenKeys.done);
        await harness.app.settle(tester);

        expect(done, findsNothing);
      });
    },
  );

  testWidgets('«تمام» tapped twice in one frame leaves the editor open', (
    tester,
  ) async {
    await withClock(noon, () async {
      await openGroupEditor(tester, rule());
      await tester.openStandingQuestions(harness.app);

      await tester.tap(done);
      await tester.tap(done);
      await harness.app.settle(tester);

      expect(find.byKey(GroupRuleEditorScreenKeys.content), findsOneWidget);
    });
  });

  testWidgets('leaving the screen with a question switched on asks first', (
    tester,
  ) async {
    await withClock(noon, () async {
      await openGroupEditor(tester, rule());
      await tester.openStandingQuestions(harness.app);
      await tester.tapKey(StandingQuestionCardKeys.toggleFor(messageQuestion));

      await harness.app.pressSystemBack(tester);

      expect(
        find.byKey(ConfirmationDialogKeys.confirmButton),
        findsOneWidget,
      );
      expect(done, findsOneWidget);
    });
  });

  testWidgets('the note compares with the question in force before the '
      'change, in the sheet and on the screen', (tester) async {
    await withClock(noon, () async {
      await openGroupEditor(
        tester,
        rule(
          next: {
            'effective_date': '2026-12-12',
            'weekdays': [
              StandingQuestionsRoutingHarness.sunday([
                StandingQuestionsRoutingHarness.asked(
                  verseQuestion,
                  visibility: 'shared',
                ),
              ]),
            ],
          },
        ),
      );
      const note = 'الإجابات اللي اتكتبت وهي «خاصة» هتفضل خاصة.';
      final onScreen = find.byKey(
        StandingQuestionCardKeys.oldAnswersFor(verseQuestion),
      );

      await tester.openStandingQuestions(harness.app);
      expect(tester.widget<Text>(onScreen).data, startsWith(note));
      await tester.tapKey(
        StandingQuestionCardKeys.visibilityFor(verseQuestion),
      );
      expect(onScreen, findsNothing);
      await harness.app.pressSystemBack(tester);
      await tester.tapKey(ConfirmationDialogKeys.confirmButton);
      await harness.app.settle(tester);

      await tester.tapKey(RuleQuestionCardKeys.selfFor(verseQuestion));
      expect(
        tester.widget<Text>(find.byKey(QuestionSheetKeys.oldAnswers)).data,
        startsWith(note),
      );
      await tester.tapKey(
        QuestionSheetKeys.visibilityFor(AnswerVisibility.private),
      );
      expect(find.byKey(QuestionSheetKeys.oldAnswers), findsNothing);
    });
  });

  testWidgets('leaving after the last day of a question is taken off asks '
      'first', (tester) async {
    await withClock(noon, () async {
      await openGroupEditor(tester, rule());
      await tester.openStandingQuestions(harness.app);
      final sunday = find.descendant(
        of: find.byKey(StandingQuestionCardKeys.selfFor(verseQuestion)),
        matching: find.byKey(WeekdayChipsKeys.dayFor(CoreWeekday.sunday)),
      );
      await tester.ensureVisible(sunday);
      await tester.tap(sunday);
      await tester.pumpAndSettle();

      await harness.app.pressSystemBack(tester);

      expect(
        find.byKey(ConfirmationDialogKeys.confirmButton),
        findsOneWidget,
      );
    });
  });
}
