import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/utils/typedefs.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/standing_questions_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_save_bar.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_sections_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_start_chips.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/standing_question_card.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../utils.dart';
import '../../support/fake_core_server.dart';
import '../../support/standing_questions_routing_harness.dart';
import '../../support/tap_key.dart';

void main() {
  const memberPath = '/v1/people/person-1/rule';
  final noon = Clock.fixed(DateTime.utc(2026, 12, 10, 10));

  late StandingQuestionsRoutingHarness harness;

  setUp(() => harness = StandingQuestionsRoutingHarness());

  tearDown(defaultTearDown);

  final done = find.byKey(StandingQuestionsScreenKeys.done);

  Future<void> openMemberRule(WidgetTester tester, {Json? upcoming}) async {
    harness.server.reply(memberPath, [
      FakeCoreReply(200, {
        'source': 'personal',
        'weekdays': [
          StandingQuestionsRoutingHarness.sunday([
            StandingQuestionsRoutingHarness.asked(verseQuestion),
            StandingQuestionsRoutingHarness.asked(
              messageQuestion,
              source: 'cohort',
            ),
          ]),
        ],
        'upcoming': ?upcoming,
      }),
      FakeCoreReply.error(500, 'internal'),
    ]);
    await harness.app.pump(tester);
    await harness.app.open(
      tester,
      const ServantMemberRuleRoute(
        cohort: standingQuestionsCohort,
        person: ResolvedPersonInfo(
          personRef: 'person-1',
          displayName: 'ماركو مينا',
        ),
      ),
    );
  }

  testWidgets("a member's removed question comes back as saved from the link, "
      "and his class's one is not switched there", (tester) async {
    await withClock(noon, () async {
      await openMemberRule(tester);
      await tester.removeQuestion(harness.app, verseQuestion);

      await tester.openStandingQuestions(harness.app);
      expect(
        tester
            .widget<SwitchListTile>(
              find.byKey(StandingQuestionCardKeys.toggleFor(messageQuestion)),
            )
            .onChanged,
        isNull,
      );
      await tester.switchAndClose(harness.app, verseQuestion);
      await tester.openStandingQuestions(harness.app);
      await tester.tapKey(
        StandingQuestionCardKeys.visibilityFor(verseQuestion),
      );
      expect(
        tester
            .widget<Text>(
              find.byKey(StandingQuestionCardKeys.oldAnswersFor(verseQuestion)),
            )
            .data,
        startsWith('الإجابات اللي اتكتبت وهي «خاصة» هتفضل خاصة.'),
      );
      await tester.tapKey(StandingQuestionsScreenKeys.done);
      await harness.app.settle(tester);
      await tester.tapKey(RuleSaveBarKeys.save);
      await harness.app.settle(tester);

      expect(harness.sentOnSunday(memberPath).single['key'], verseQuestion);
      expect(harness.sentOnSunday(memberPath).single['question'], {
        'visibility': 'shared',
        'counts_in_points': true,
      });
    });
  });

  testWidgets('the note on the screen compares with the question in force '
      'before the change', (tester) async {
    await withClock(noon, () async {
      await openMemberRule(
        tester,
        upcoming: {
          'effective_date': '2026-12-11',
          'source': 'personal',
          'weekdays': [
            StandingQuestionsRoutingHarness.sunday([
              StandingQuestionsRoutingHarness.asked(
                verseQuestion,
                visibility: 'shared',
              ),
            ]),
          ],
        },
      );
      await tester.tapKey(RuleStartChipsKeys.tomorrow);
      await tester.openStandingQuestions(harness.app);
      final onScreen = find.byKey(
        StandingQuestionCardKeys.oldAnswersFor(verseQuestion),
      );

      expect(
        tester.widget<Text>(onScreen).data,
        startsWith('الإجابات اللي اتكتبت وهي «خاصة» هتفضل خاصة.'),
      );
      await tester.tapKey(
        StandingQuestionCardKeys.visibilityFor(verseQuestion),
      );
      expect(onScreen, findsNothing);
    });
  });

  testWidgets("the link of a member's rule tapped twice in one frame opens "
      'one screen', (tester) async {
    await withClock(noon, () async {
      await openMemberRule(tester);

      await tester.tapTwiceInOneFrame(
        harness.app,
        RuleSectionsViewKeys.standingQuestions,
      );
      await tester.tapKey(StandingQuestionsScreenKeys.done);
      await harness.app.settle(tester);

      expect(done, findsNothing);
    });
  });
}
