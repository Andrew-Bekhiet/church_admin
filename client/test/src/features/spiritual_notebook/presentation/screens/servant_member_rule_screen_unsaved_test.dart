import 'dart:async';

import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/add_rule_item_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/add_rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/custom_item_form.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_add_item_button.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_start_chips.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tile.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_rule_screen_harness.dart';
import '../../support/tap_key.dart';

void main() {
  const effectiveDate = '2026-11-21';
  const ownPrayerKey = 'prayer_prime';
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو مينا',
  );

  late MemberRuleScreenHarness harness;
  late FakeCoreServer server;
  late String rulePath;

  /// The body of the one rule the screen saved.
  Object? sentRule() => server
      .requestsTo(rulePath)
      .where((request) => request.method == 'PUT')
      .single
      .data;

  setUp(() {
    harness = MemberRuleScreenHarness(
      person: person,
      cohort: classCohort,
      permissions: const {
        UserPermission.approved,
        UserPermission.readAllData,
        UserPermission.writeAllData,
      },
    );
    server = harness.server;
    rulePath = harness.rulePath;
  });

  tearDown(defaultTearDown);

  group('ServantMemberRuleScreen unsaved changes', () {
    const everyDayRule = FakeCoreReply(200, {
      'source': 'personal',
      'effective_date': effectiveDate,
      'full_rule_source': {'kind': 'personal'},
      'offered_items': [
        {'key': ownPrayerKey, 'type': 'check', 'target': 1},
      ],
      'weekdays': [
        {
          'weekday': 0,
          'items': [
            {'key': ownPrayerKey, 'type': 'check', 'target': 1},
          ],
        },
      ],
    });

    setUp(() => server.reply(rulePath, [everyDayRule]));

    Future<void> removePrayer(WidgetTester tester) async {
      await tester.tapKey(RuleEntryTileKeys.tileFor(ownPrayerKey));
      await tester.tapKey(RuleItemSheetKeys.remove);
    }

    Future<void> goBack(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
    }

    testWidgets('back with an item removed asks before it is lost', (
      tester,
    ) async {
      await harness.pumpScreen(tester);
      await removePrayer(tester);

      await goBack(tester);

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
    });

    testWidgets('back with only another first day asks too', (tester) async {
      await harness.pumpScreen(tester);
      await tester.tapKey(RuleStartChipsKeys.tomorrow);

      await goBack(tester);

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
    });

    testWidgets('an item removed in its sheet is left out of the saved rule', (
      tester,
    ) async {
      await harness.pumpScreen(tester);
      await removePrayer(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(
        [
          if (sentRule() case {'weekdays': final List<Object?> days})
            for (final day in days)
              if (day case {'items': final List<Object?> items}) ...items,
        ],
        isEmpty,
      );
    });

    testWidgets('a failed save is said beside the button, with the change '
        'kept', (tester) async {
      server.reply(rulePath, [everyDayRule, const FakeCoreReply.offline()]);
      await harness.pumpScreen(tester);
      await removePrayer(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(find.byKey(RuleSaveBarKeys.error), findsOneWidget);
      expect(
        find.byKey(RuleEntryTileKeys.daysFor(ownPrayerKey)),
        findsNothing,
      );
    });

    testWidgets('a refused save takes the button away and says why', (
      tester,
    ) async {
      server.reply(rulePath, [
        everyDayRule,
        FakeCoreReply.error(403, 'forbidden'),
      ]);
      await harness.pumpScreen(tester);
      await removePrayer(tester);

      await tester.tapKey(RuleSaveBarKeys.save);

      expect(find.byKey(RuleSaveBarKeys.save), findsNothing);
      expect(
        tester
            .widget<Text>(find.byKey(ServantMemberRuleScreenKeys.outcome))
            .data,
        'ليست لديك صلاحية تعديل القانون والمستوى',
      );
    });

    testWidgets('a second activation of an item opens no second sheet', (
      tester,
    ) async {
      await harness.pumpScreen(tester);
      final open = tester
          .widget<RuleTile>(
            find.byKey(RuleEntryTileKeys.tileFor(ownPrayerKey)),
          )
          .onTap;

      open?.call();
      open?.call();
      await tester.pumpAndSettle();

      expect(find.byKey(RuleItemSheetKeys.self), findsOneWidget);
    });

    testWidgets('a second activation of «ضيف بند» opens no second sheet', (
      tester,
    ) async {
      await harness.pumpScreen(tester, groupRulesOn: true);
      final open = tester
          .widget<RuleAddItemButton>(
            find.byKey(ServantMemberRuleScreenKeys.addItem),
          )
          .onPressed;

      open?.call();
      open?.call();
      await tester.pumpAndSettle();

      expect(find.byType(AddRuleItemSheet), findsOneWidget);
    });

    testWidgets('a second activation of adding an item leaves the screen '
        'behind the sheet', (tester) async {
      await harness.pumpScreen(tester, groupRulesOn: true);
      await tester.tapKey(ServantMemberRuleScreenKeys.addItem);
      await tester.tapKey(
        AddRuleItemSheetKeys.choiceFor(AddRuleItemChoice.custom),
      );
      await tester.enterText(find.byKey(CustomItemFormKeys.title), 'زيارة');
      final add = tester
          .widget<FilledButton>(find.byKey(CustomItemFormKeys.submit))
          .onPressed;

      add?.call();
      add?.call();
      await tester.pumpAndSettle();

      expect(find.byKey(ServantMemberRuleScreenKeys.content), findsOneWidget);
    });

    testWidgets('back while an unchanged rule is saved asks too', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(rulePath, [everyDayRule, answer.future]);
      await harness.pumpScreen(tester);
      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.pump();

      await goBack(tester);

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
      answer.complete(everyDayRule);
      await tester.pumpAndSettle();
    });
  });
}
