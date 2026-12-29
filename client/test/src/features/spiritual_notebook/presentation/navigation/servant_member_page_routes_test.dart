import 'dart:async';

import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_medals_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_entry_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_item_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_medal_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_rule_card.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisel/kaisel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_screen_harness.dart';
import '../../support/tap_key.dart';

void main() {
  const person = MemberScreenHarness.person;
  const rulePath = '/v1/people/person-1/rule';
  const ownPrayerKey = 'prayer_prime';
  const everyDayRule = FakeCoreReply(200, {
    'source': 'personal',
    'effective_date': '2026-11-21',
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

  late MemberScreenHarness harness;
  late FakeCoreServer server;

  setUp(() {
    harness = MemberScreenHarness()
      ..setUp({UserPermission.readAllData, UserPermission.writeAllData});
    server = harness.server..reply(rulePath, [everyDayRule]);
  });
  tearDown(defaultTearDown);

  Future<KaiselRouter<AppRoute>> pumpPage(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    return harness.pumpPage(tester);
  }

  group("a member's rule opened from his page", () {
    Future<void> openRule(WidgetTester tester) =>
        tester.tapKey(ServantMemberRuleCardKeys.self);

    Future<void> openAndRemovePrayer(WidgetTester tester) async {
      await openRule(tester);
      await tester.tapKey(RuleEntryTileKeys.tileFor(ownPrayerKey));
      await tester.tapKey(RuleItemSheetKeys.remove);
    }

    testWidgets('the app bar back on an edited rule asks first', (
      tester,
    ) async {
      await pumpPage(tester);
      await openAndRemovePrayer(tester);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(find.byKey(ConfirmationDialogKeys.confirmButton), findsOneWidget);
    });

    testWidgets('staying after the question keeps the edited rule open', (
      tester,
    ) async {
      final router = await pumpPage(tester);
      await openAndRemovePrayer(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tapKey(ConfirmationDialogKeys.cancelButton);

      expect(router.stack.last, isA<ServantMemberRuleRoute>());
      expect(find.byKey(RuleSaveBarKeys.save), findsOneWidget);
    });

    testWidgets('leaving after the system back asked returns to his page', (
      tester,
    ) async {
      final router = await pumpPage(tester);
      await openAndRemovePrayer(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      await tester.tapKey(ConfirmationDialogKeys.confirmButton);

      expect(router.stack, const [
        ServantMemberRoute(
          cohort: MemberScreenHarness.classCohort,
          person: person,
        ),
      ]);
    });

    testWidgets('back during a save asks, and leaving returns to his page', (
      tester,
    ) async {
      final answer = Completer<FakeCoreReply>();
      server.reply(rulePath, [everyDayRule, everyDayRule, answer.future]);
      final router = await pumpPage(tester);
      await openRule(tester);
      await tester.tap(find.byKey(RuleSaveBarKeys.save));
      await tester.pump();

      await tester.tap(find.byType(BackButton));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(ConfirmationDialogKeys.confirmButton));
      await tester.pump(const Duration(seconds: 1));
      answer.complete(everyDayRule);
      await tester.pumpAndSettle();

      expect(router.stack, hasLength(1));
    });

    testWidgets('closing it reads his rule again', (tester) async {
      await pumpPage(tester);
      await openRule(tester);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      expect(server.requestsTo(rulePath), hasLength(3));
    });

    testWidgets('closing it after his page is gone reads nothing', (
      tester,
    ) async {
      final router = await pumpPage(tester);
      await openRule(tester);
      await tester.pumpWidget(const SizedBox());

      await router.pop();
      await tester.pumpAndSettle();

      expect(server.requestsTo(rulePath), hasLength(2));
    });

    testWidgets('two taps on his rule card open one rule screen', (
      tester,
    ) async {
      final router = await pumpPage(tester);
      await tester.ensureVisible(find.byKey(ServantMemberRuleCardKeys.self));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ServantMemberRuleCardKeys.self));
      await tester.tap(find.byKey(ServantMemberRuleCardKeys.self));
      await tester.pumpAndSettle();

      expect(router.stack, hasLength(2));
    });
  });

  group("a member's medals opened from his page", () {
    testWidgets('are the ones he earned', (tester) async {
      server.reply('/v1/people/${person.personRef}/medals', [
        const FakeCoreReply(200, {
          'earned': [
            {
              'key': 'streak_7',
              'category': 'streak',
              'grade': 'bronze',
              'awarded_on': '2026-11-21',
            },
          ],
        }),
      ]);
      await pumpPage(tester);

      await tester.tapKey(ServantMemberContentKeys.medalsTile);

      expect(
        find.byKey(ServantMedalTileKeys.selfFor('streak_7')),
        findsOneWidget,
      );
    });

    testWidgets('are titled with his first name', (tester) async {
      await pumpPage(tester);

      await tester.tapKey(ServantMemberContentKeys.medalsTile);

      expect(
        tester
            .widget<Text>(find.byKey(ServantMemberMedalsScreenKeys.title))
            .data,
        'أوسمة ماركو',
      );
    });

    testWidgets('open once after two taps', (tester) async {
      final router = await pumpPage(tester);
      await tester.ensureVisible(
        find.byKey(ServantMemberContentKeys.medalsTile),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(ServantMemberContentKeys.medalsTile));
      await tester.tap(find.byKey(ServantMemberContentKeys.medalsTile));
      await tester.pumpAndSettle();

      expect(router.stack, hasLength(2));
    });
  });
}
