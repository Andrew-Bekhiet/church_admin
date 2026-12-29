import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_rule_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_screen_harness.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const person = MemberScreenHarness.person;
  const classCohort = MemberScreenHarness.classCohort;

  late MemberScreenHarness harness;

  setUp(() => harness = MemberScreenHarness()..setUp(const {}));
  tearDown(defaultTearDown);

  group("a page with nothing of the notebook's to show", () {
    for (final (what, code, error, key) in [
      (
        'not synced',
        404,
        'person_not_synced',
        ServantMemberScreenKeys.notSynced,
      ),
      (
        'turned off',
        403,
        'feature_disabled',
        ServantMemberScreenKeys.featureDisabled,
      ),
    ]) {
      for (final groupRulesOn in [false, true]) {
        final rules = groupRulesOn ? 'on' : 'off';

        testWidgets('$what, offers the way to his rule only with group rules '
            'off (they are $rules)', (tester) async {
          harness.useFlags(groupRulesOn: groupRulesOn);
          harness.server.reply(harness.summaryPath, [
            FakeCoreReply.error(code, error),
          ]);

          await harness.pumpPage(tester);

          expect(find.byKey(key), findsOneWidget);
          expect(
            find.byKey(ServantMemberRuleCardKeys.self),
            groupRulesOn ? findsNothing : findsOneWidget,
          );
        });
      }
    }

    for (final groupRulesOn in [false, true]) {
      final rules = groupRulesOn ? 'on' : 'off';

      testWidgets('coming soon, offers the way to his rule only with group '
          'rules off (they are $rules)', (tester) async {
        harness.useFlags(groupRulesOn: groupRulesOn, followUpOn: false);

        await harness.pumpPage(tester);

        expect(
          find.byKey(ServantMemberScreenKeys.comingSoon),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantMemberRuleCardKeys.self),
          groupRulesOn ? findsNothing : findsOneWidget,
        );
      });
    }

    for (final groupRulesOn in [false, true]) {
      final rules = groupRulesOn ? 'on' : 'off';

      testWidgets('still loading, offers the way to his rule only with group '
          'rules off (they are $rules)', (tester) async {
        harness.useFlags(groupRulesOn: groupRulesOn);
        final answer = Completer<FakeCoreReply>();
        harness.server.reply(harness.summaryPath, [answer.future]);

        await SpiritualNotebookTestApp.pump(
          tester,
          const ServantMemberScreen(cohort: classCohort, person: person),
          disableAnimations: true,
        );
        await tester.pump();

        expect(
          find.byKey(ServantMemberRuleCardKeys.self),
          groupRulesOn ? findsNothing : findsOneWidget,
        );
        answer.complete(const FakeCoreReply.offline());
        await tester.pumpAndSettle();
      });
    }

    testWidgets('fits a narrow screen with large text', (tester) async {
      tester.view
        ..physicalSize = const Size(320, 480)
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      harness.server.reply(harness.summaryPath, [
        FakeCoreReply(200, {'person_ref': person.personRef, 'linked': false}),
      ]);

      await harness.pumpPage(tester);
      await tester.tapKey(ServantMemberRuleCardKeys.self);

      expect(find.byType(ServantMemberRuleScreen), findsOneWidget);
    });
  });
}
