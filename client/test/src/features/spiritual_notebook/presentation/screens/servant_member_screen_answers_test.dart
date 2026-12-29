import 'dart:async';

import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/encouragement_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/person_answers_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/person_answers_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_privacy_line.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_rule_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/member_screen_harness.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/tap_key.dart';

void main() {
  const oldLine = 'مش بتشوف كتابته ولا خزنته ولا مراجعة نفسه.';
  const newLine = 'مش بتشوف خزنته ولا مراجعة نفسه، ولا إجاباته الخاصة.';

  late MemberScreenHarness harness;

  FakeCoreReply page(String words, {String day = '2026-11-24'}) =>
      FakeCoreReply(200, {
        'items': [
          {
            'day': day,
            'question_text': 'اتعلمت إيه؟',
            'shared': true,
            'text': words,
          },
        ],
      });

  int reads() => harness.server.requestsTo(harness.answersPath).length;

  String? privacyLine(WidgetTester tester) =>
      tester.widget<Text>(find.byKey(ServantMemberPrivacyLineKeys.words)).data;

  Finder card() => find.byKey(PersonAnswersCardKeys.self);

  setUpAll(() => initializeDateFormatting('ar_EG'));

  setUp(() {
    harness = MemberScreenHarness()..setUp({});
    harness.server.reply(harness.answersPath, [page('طمنتني')]);
  });

  tearDown(defaultTearDown);

  Future<void> pumpTall(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(800, 3000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await harness.pumpPage(tester);
  }

  group("A member's page with his answers", () {
    testWidgets('shows them under the last seven days, read once, and says '
        'what stays private', (tester) async {
      harness.useQuestions();

      await pumpTall(tester);

      expect(
        tester.getTopLeft(card()).dy,
        greaterThan(
          tester
              .getBottomLeft(
                find.byKey(ServantMemberContentKeys.lastSevenDays),
              )
              .dy,
        ),
      );
      expect(
        tester.getBottomLeft(card()).dy,
        lessThan(
          tester.getTopLeft(find.byKey(ServantMemberRuleCardKeys.self)).dy,
        ),
      );
      expect(privacyLine(tester), newLine);
      expect(reads(), 1);
    });

    testWidgets('without questions is as before and asks for no answer', (
      tester,
    ) async {
      await pumpTall(tester);

      expect(card(), findsNothing);
      expect(privacyLine(tester), oldLine);
      expect(reads(), 0);
    });

    testWidgets('of someone who has not activated the app asks for no answer', (
      tester,
    ) async {
      harness.useQuestions();
      harness.server.reply(harness.summaryPath, [
        FakeCoreReply(200, {
          'person_ref': MemberScreenHarness.person.personRef,
          'linked': false,
        }),
      ]);

      await pumpTall(tester);

      expect(find.byKey(ServantMemberScreenKeys.unlinked), findsOneWidget);
      expect(reads(), 0);
    });

    testWidgets('says each pull that could not read them again', (
      tester,
    ) async {
      harness.useQuestions();
      harness.server.reply(harness.answersPath, [
        page('طمنتني'),
        const FakeCoreReply.offline(),
      ]);
      await harness.pumpPage(tester);
      final said = find.byKey(ServantMemberScreenKeys.answersReloadError);
      Future<void> pull() async {
        await tester.fling(
          find.byKey(ServantMemberContentKeys.tree),
          const Offset(0, 400),
          1000,
        );
        await tester.pumpAndSettle();
      }

      await pull();
      expect(said, findsOneWidget);
      ScaffoldMessenger.of(tester.element(said)).removeCurrentSnackBar();
      await tester.pumpAndSettle();
      await pull();

      expect(said, findsOneWidget);
    });

    testWidgets('leaves a pull on the open list for the list to say', (
      tester,
    ) async {
      harness.useQuestions();
      harness.server.reply(harness.answersPath, [
        page('طمنتني'),
        const FakeCoreReply.offline(),
      ]);
      await pumpTall(tester);
      await tester.tapKey(PersonAnswersCardKeys.all);
      final said = find.byKey(PersonAnswersScreenKeys.reloadError);

      await tester.fling(
        find.byKey(PersonAnswersScreenKeys.refresh),
        const Offset(0, 1200),
        1000,
      );
      await tester.pumpAndSettle();
      expect(said, findsOneWidget);
      ScaffoldMessenger.of(tester.element(said)).removeCurrentSnackBar();
      await tester.pumpAndSettle();

      expect(
        find.byKey(ServantMemberScreenKeys.answersReloadError),
        findsNothing,
      );
    });

    testWidgets('asks for no answer while follow-up is off', (tester) async {
      harness
        ..useQuestions()
        ..useFlags(groupRulesOn: true, followUpOn: false);

      await pumpTall(tester);

      expect(reads(), 0);
    });

    testWidgets('asks for no answer on a pull once follow-up is turned off '
        'under the open page', (tester) async {
      harness.useQuestions();
      await harness.pumpPage(tester);
      harness.turnFollowUpOff();

      await tester.fling(
        find.byKey(ServantMemberContentKeys.tree),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(ServantMemberScreenKeys.comingSoon), findsOneWidget);
      expect(reads(), 1);
    });

    testWidgets('that the Core has off shows none, and the line as before', (
      tester,
    ) async {
      harness.useQuestions();
      harness.server.reply(harness.answersPath, [
        FakeCoreReply.error(403, 'feature_disabled'),
      ]);

      await pumpTall(tester);

      expect(card(), findsNothing);
      expect(privacyLine(tester), oldLine);
    });

    testWidgets('says nothing of them while the Core has not answered', (
      tester,
    ) async {
      harness.useQuestions();
      final held = Completer<FakeCoreReply>();
      harness.server.reply(harness.answersPath, [held.future]);

      await pumpTall(tester);

      expect(card(), findsNothing);
      expect(privacyLine(tester), oldLine);
      held.complete(page('طمنتني'));
      await tester.pumpAndSettle();
      expect(privacyLine(tester), newLine);
    });

    testWidgets('offers to read them again after a failure', (tester) async {
      harness.useQuestions();
      harness.server.reply(harness.answersPath, [
        const FakeCoreReply.offline(),
        page('طمنتني'),
      ]);
      await pumpTall(tester);

      await tester.tapKey(PersonAnswersCardKeys.retry);

      expect(
        find.byKey(
          PersonAnswersCardKeys.answerFor('2026-11-24', ''),
        ),
        findsOneWidget,
      );
    });

    testWidgets('reads nothing again when he comes back from a sheet', (
      tester,
    ) async {
      harness.useQuestions();
      await pumpTall(tester);

      await tester.tapKey(ServantMemberContentKeys.encourageButton);
      await tester.tapKey(EncouragementSheetKeys.backButton);

      expect(card(), findsOneWidget);
      expect(reads(), 1);
    });

    testWidgets('opens one list of all of them for a second tap, which reads '
        'nothing again', (tester) async {
      harness.useQuestions();
      await pumpTall(tester);

      await tester.tap(find.byKey(PersonAnswersCardKeys.all));
      await tester.tap(
        find.byKey(PersonAnswersCardKeys.all),
        warnIfMissed: false,
      );
      await tester.pumpAndSettle();

      expect(find.byKey(PersonAnswersScreenKeys.refresh), findsOneWidget);
      expect(reads(), 1);

      Navigator.of(
        tester.element(find.byKey(PersonAnswersScreenKeys.refresh)),
      ).pop();
      await tester.pumpAndSettle();

      expect(find.byKey(PersonAnswersScreenKeys.refresh), findsNothing);
      expect(card(), findsOneWidget);
      expect(reads(), 1);
    });

    testWidgets('reads them again on a pull of the page', (tester) async {
      harness.useQuestions();
      harness.server.reply(harness.answersPath, [
        page('طمنتني'),
        page('فرحتني', day: '2026-11-25'),
      ]);
      await pumpTall(tester);

      await tester.fling(
        find.byKey(ServantMemberContentKeys.tree),
        const Offset(0, 1500),
        1000,
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(PersonAnswersCardKeys.answerFor('2026-11-25', '')),
        findsOneWidget,
      );
      expect(reads(), 2);
    });

    for (final brightness in Brightness.values) {
      testWidgets('keeps its line about what stays private readable on a '
          'small phone with large text, in ${brightness.name}', (
        tester,
      ) async {
        tester.view
          ..physicalSize = const Size(320, 420)
          ..devicePixelRatio = 1;
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await SpiritualNotebookTestApp.pump(
          tester,
          const ServantMemberPrivacyLine(showsAnswers: true),
          brightness: brightness,
        );

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      });
    }
  });
}
