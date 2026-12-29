import 'dart:async';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_own_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/custom_item_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_items_editor.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/own_items_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../test_provider_scope.dart';
import '../../support/fake_core_server.dart';
import '../../support/own_rule_screen_harness.dart';
import '../../support/own_rule_server.dart';
import '../../support/tap_key.dart';

void main() {
  late OwnRuleScreenHarness harness;
  late KaiselRouterConfig<AppRoute> router;

  setUpAll(() => initializeDateFormatting('ar_EG'));

  setUp(() {
    harness = OwnRuleScreenHarness()..install();
    harness.server
      ..reply(OwnRuleReplies.ownRulePath, [
        OwnRuleReplies.ownRule((_) => []),
      ])
      ..reply(OwnRuleReplies.rulePath, [OwnRuleReplies.rule()]);
  });

  tearDown(resetGlobalProviderContainer);

  /// His rule, the editor over it and a free item added there.
  Future<void> addAnItem(WidgetTester tester) async {
    useTallView(tester);
    router = KaiselRouterConfig<AppRoute>(
      initial: const ServantOwnRuleRoute(
        profileId: OwnRuleReplies.profileId,
        displayName: 'مينا',
      ),
      builder: (context, route) => switch (route) {
        ServantOwnRuleRoute() => const ServantOwnRuleScreen(
          profileId: OwnRuleReplies.profileId,
          displayName: 'مينا',
        ),
        final OwnItemsRoute own => own.build(context),
        _ => const Scaffold(),
      },
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      TestProviderScope(
        child: TranslationProvider(
          child: MaterialApp.router(routerConfig: router),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapKey(OwnItemsSectionKeys.add);
    await tester.tapKey(OwnItemsEditorKeys.addItem);
    await tester.tapKey(
      AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom),
    );
    await tester.enterText(find.byKey(CustomItemFormKeys.title), 'مكالمة');
    await tester.tapKey(CustomItemFormKeys.submit);
  }

  testWidgets('a save closes the editor, and what it saved shows though '
      'reading it again fails', (tester) async {
    harness.server.reply(OwnRuleReplies.ownRulePath, [
      OwnRuleReplies.ownRule((_) => []),
      OwnRuleReplies.ownRule((_) => []),
      OwnRuleReplies.ownRule((_) => []),
      const FakeCoreReply.offline(),
    ]);
    await addAnItem(tester);

    await tester.tapKey(RuleSaveBarKeys.save);

    expect(router.router.stack, hasLength(1));
    expect(harness.ownRuleRequests, ['GET', 'GET', 'GET', 'PUT', 'GET']);
    expect(find.byKey(OwnItemsSectionKeys.empty), findsNothing);
  });

  testWidgets('a save answered after he left closes nothing more', (
    tester,
  ) async {
    final answer = Completer<FakeCoreReply>();
    harness.server.saves.add(answer.future);
    await addAnItem(tester);
    await tester.tap(find.byKey(RuleSaveBarKeys.save));
    await tester.pump();

    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
    await tester.pump(const Duration(milliseconds: 50));
    answer.complete(const FakeCoreReply.offline());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(router.router.stack, hasLength(1));
  });
}
