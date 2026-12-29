import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/own_items_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/custom_item_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_items_editor.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/fake_core_server.dart';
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
    testWidgets('closes once what he added is saved', (tester) async {
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(saved, 1);
      expect(harness.ownRuleRequests, ['GET', 'GET', 'PUT']);
    });

    testWidgets('a second tap while saving sends nothing more', (tester) async {
      final answer = Completer<FakeCoreReply>();
      harness.server.saves.add(answer.future);
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.pump();
      await tester.tap(find.byKey(RuleSaveBarKeys.save), warnIfMissed: false);
      await tester.pump();

      expect(saveAction(tester), isNull);
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
      expect(harness.ownRuleRequests, ['GET', 'GET', 'PUT']);
    });

    testWidgets('leaving during a save asks first', (tester) async {
      final answer = Completer<FakeCoreReply>();
      harness.server.saves.add(answer.future);
      await pumpScreen(tester);
      await addFreeItem(tester);
      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.pump();

      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
    });

    testWidgets('an item tapped as he saves opens nothing over the save', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      harness.server.saves.add(answer.future);
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.tap(find.byKey(RuleEntryTileKeys.tileFor('c_0a1b2c3d')));
      await tester.pump(const Duration(seconds: 1));

      expect(find.byKey(RuleItemSheetKeys.self), findsNothing);
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
    });

    testWidgets('an add tapped as he saves opens nothing over the save', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      harness.server.saves.add(answer.future);
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.tap(find.byKey(OwnItemsEditorKeys.addItem));
      await tester.pump(const Duration(seconds: 1));

      expect(
        find.byKey(AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom)),
        findsNothing,
      );
      answer.complete(const FakeCoreReply.offline());
      await tester.pumpAndSettle();
    });

    testWidgets('a save tapped as an item opens sends nothing', (tester) async {
      await pumpScreen(tester);
      await addFreeItem(tester);

      final save = saveAction(tester);

      await tester.tap(find.byKey(RuleEntryTileKeys.tileFor('c_0a1b2c3d')));
      // The navigator takes the pointer itself; the action is what is left.
      save?.call();
      await tester.pumpAndSettle();

      expect(harness.ownRuleRequests, ['GET']);
    });

    testWidgets('items changed elsewhere are said so and nothing is sent', (
      tester,
    ) async {
      harness.server.reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => [OwnRuleReplies.visit()]),
        OwnRuleReplies.ownRule((_) => []),
      ]);
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        textOf(tester, RuleSaveBarKeys.error),
        startsWith('بنودك اتغيّرت من مكان تاني.'),
      );
      expect(harness.ownRuleRequests, ['GET', 'GET']);
      expect(saveAction(tester), isNotNull);
    });

    testWidgets('a save answered with other items is not called saved', (
      tester,
    ) async {
      harness.server.saves.add(
        OwnRuleReplies.ownRule((_) => [OwnRuleReplies.visit()]),
      );
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        textOf(tester, RuleSaveBarKeys.error),
        startsWith('ما اتأكدناش إن بنودك اتحفظت.'),
      );
      expect(find.byKey(OwnItemsScreenKeys.outcome), findsNothing);
      expect(saved, 0);
    });

    testWidgets('tells him what his rule has taken since', (tester) async {
      harness.server.reply(OwnRuleReplies.rulePath, [
        OwnRuleReplies.rule(
          (day) => [
            if (day == 0)
              OwnRuleReplies.free(
                'c_0a1b2c3d',
                'زيارة مريض',
                source: 'personal',
              ),
          ],
        ),
      ]);
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        textOf(tester, OwnItemsScreenKeys.outcome),
        'اتحفظت بنودك. اللي في قانونك ما حفظناهوش تاني في أيامه: زيارة مريض',
      );
    });

    testWidgets('tells him of several items his rule has taken', (
      tester,
    ) async {
      harness.server
        ..reply(OwnRuleReplies.ownRulePath, [
          OwnRuleReplies.ownRule(
            (_) => [
              OwnRuleReplies.visit(),
              OwnRuleReplies.free('c_11111111', 'قراءة'),
            ],
          ),
        ])
        ..reply(OwnRuleReplies.rulePath, [
          OwnRuleReplies.rule(
            (_) => [
              OwnRuleReplies.free(
                'c_0a1b2c3d',
                'زيارة مريض',
                source: 'cohort',
              ),
              OwnRuleReplies.free('c_11111111', 'قراءة', source: 'cohort'),
            ],
          ),
        ]);
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        textOf(tester, OwnItemsScreenKeys.outcome),
        'اتحفظت بنودك. اللي في قانونك ما حفظناهمش تاني في أيامهم: '
        'زيارة مريض، قراءة',
      );
    });

    testWidgets('a refused save says why and keeps his item', (tester) async {
      harness.server.saves.add(FakeCoreReply.error(422, 'validation_failed'));
      await pumpScreen(tester);
      await addFreeItem(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        textOf(tester, RuleSaveBarKeys.error),
        endsWith('\nvalidation_failed'),
      );
      expect(saveAction(tester), isNotNull);
      expect(find.byKey(OwnItemsEditorKeys.empty), findsNothing);
      expect(saved, 0);
    });
  });
}
