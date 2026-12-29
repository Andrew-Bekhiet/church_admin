import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/own_items_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/core_status_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/custom_item_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_items_editor.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/question_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_core_server.dart';
import '../../support/notebook_contrast.dart';
import '../../support/own_rule_screen_harness.dart';
import '../../support/own_rule_server.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  late OwnRuleScreenHarness harness;
  late int saved;

  void install({
    Set<CoreFeature> features = const {
      CoreFeature.ownRule,
      CoreFeature.ruleQuestions,
    },
  }) {
    harness = OwnRuleScreenHarness()..install(features: features);
    harness.server
      ..reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => [OwnRuleReplies.visit()]),
      ])
      ..reply(OwnRuleReplies.rulePath, [
        OwnRuleReplies.rule((_) => [OwnRuleReplies.visit()]),
      ]);
  }

  setUp(() {
    install();
    saved = 0;
  });

  tearDown(resetGlobalProviderContainer);

  Future<void> pumpScreen(WidgetTester tester, {String? itemKey}) async {
    useTallView(tester);
    await SpiritualNotebookTestApp.pump(
      tester,
      OwnItemsScreen(
        profileId: OwnRuleReplies.profileId,
        itemKey: itemKey,
        onSaved: (_) => saved++,
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> addFreeItem(WidgetTester tester) async {
    await tester.tapKey(OwnItemsEditorKeys.addItem);
    await tester.tapKey(
      AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom),
    );
    await tester.enterText(find.byKey(CustomItemFormKeys.title), 'مكالمة');
    await tester.tapKey(CustomItemFormKeys.submit);
  }

  VoidCallback? saveAction(WidgetTester tester) => tester
      .widget<ButtonStyleButton>(find.byKey(RuleSaveBarKeys.save))
      .onPressed;

  String? textOf(WidgetTester tester, Key key) =>
      tester.widget<Text>(find.byKey(key)).data;

  group('OwnItemsScreen', () {
    testWidgets('has nothing to save until he changes something', (
      tester,
    ) async {
      await pumpScreen(tester);

      expect(saveAction(tester), isNull);
    });

    testWidgets('asks before leaving what he has not saved', (tester) async {
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
    });

    testWidgets('a day past the limit names the day and cannot be saved', (
      tester,
    ) async {
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule(
          (day) => [
            if (day == 5)
              for (int i = 0; i < 21; i++)
                OwnRuleReplies.free('c_000000${10 + i}', 'بند $i'),
          ],
        ),
      ]);

      await pumpScreen(tester);

      expect(
        textOf(tester, RuleSaveBarKeys.error),
        contains(CoreWeekday.friday.label),
      );
      expect(saveAction(tester), isNull);
    });

    testWidgets('an item that would pass the limit is refused at the add', (
      tester,
    ) async {
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule(
          (day) => [
            if (day == 5)
              for (int i = 0; i < 20; i++)
                OwnRuleReplies.free('c_000000${10 + i}', 'بند $i'),
          ],
        ),
      ]);
      await pumpScreen(tester);

      await addFreeItem(tester);

      expect(
        textOf(tester, OwnItemsScreenKeys.outcome),
        contains(CoreWeekday.friday.label),
      );
      expect(saveAction(tester), isNull);
    });

    testWidgets('a question of his own is not offered to anyone', (
      tester,
    ) async {
      await pumpScreen(tester);
      await tester.tapKey(OwnItemsEditorKeys.addItem);

      await tester.tapKey(
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
      );

      expect(find.byKey(QuestionSheetKeys.submit), findsOneWidget);
      expect(
        find.byKey(QuestionSheetKeys.visibilityFor(AnswerVisibility.shared)),
        findsNothing,
      );
      expect(find.byKey(QuestionSheetKeys.countsInPoints), findsNothing);
    });

    testWidgets('opens on the item he tapped', (tester) async {
      await pumpScreen(tester, itemKey: 'c_0a1b2c3d');

      expect(find.byKey(RuleItemSheetKeys.self), findsOneWidget);
    });

    testWidgets('a failed reading can be tried again', (tester) async {
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        const FakeCoreReply.offline(),
        OwnRuleReplies.ownRule((_) => [OwnRuleReplies.visit()]),
      ]);
      await pumpScreen(tester);
      expect(find.byKey(OwnItemsScreenKeys.loadFailed), findsOneWidget);

      await tester.tap(
        find.byKey(CoreStatusViewKeys.action),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(OwnItemsScreenKeys.editor), findsOneWidget);
    });

    testWidgets('a removed question is marked as going', (tester) async {
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule(
          (_) => [
            {
              'key': 'q_44444444',
              'type': 'check',
              'target': 1,
              'title': 'اتعلمت إيه؟',
              'question': {
                'text': 'اتعلمت إيه؟',
                'answer_kind': 'text',
                'visibility': 'private',
                'counts_in_points': false,
              },
              'source': {'kind': 'own'},
            },
          ],
        ),
      ]);
      await pumpScreen(tester);
      final mark = find.byKey(RuleQuestionListKeys.removedFor('q_44444444'));
      expect(mark, findsNothing);
      await tester.tapKey(RuleQuestionCardKeys.textFor('q_44444444'));

      await tester.tapKey(QuestionSheetKeys.remove);

      expect(tester.widget<RuleTag>(mark).label, 'هيتشال لما تحفظ');
    });

    testWidgets('with questions off for him none is offered or asked for', (
      tester,
    ) async {
      resetGlobalProviderContainer();
      install(features: {CoreFeature.ownRule});
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => []),
      ]);
      await pumpScreen(tester);

      expect(
        textOf(tester, OwnItemsEditorKeys.empty),
        'ضيف لنفسك بند أو قراية فوق قانونك.',
      );
      await tester.tapKey(OwnItemsEditorKeys.addItem);
      expect(
        find.byKey(
          AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.question),
        ),
        findsNothing,
      );
      expect(harness.server.requestsTo('/v1/rule-questions'), isEmpty);
    });

    for (final dark in [false, true]) {
      testWidgets('it reads at 320 wide and text 2, dark: $dark', (
        tester,
      ) async {
        tester.view.physicalSize = const Size(320, 2400);
        tester.view.devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await SpiritualNotebookTestApp.pump(
          tester,
          OwnItemsScreen(
            profileId: OwnRuleReplies.profileId,
            onSaved: (_) {},
          ),
          theme: NotebookContrast.appTheme(dark: dark),
        );
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      });
    }
  });
}
