import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_member_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_tree_stage_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_contact_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_rule_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tree_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip_day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/medal_fixtures.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  setUpAll(() => initializeDateFormatting('ar_EG'));

  const person = ResolvedPersonInfo(
    personRef: 'person-1',
    displayName: 'ماركو مينا',
    phone: '01200000000',
    birthDate: '2012-05-01',
  );
  const summary = PersonSummary(
    personRef: 'person-1',
    linked: true,
    needsEncouragement: false,
    level: 3,
    part: 2,
    streak: 9,
    medals: 4,
    completeDaysLast7: 5,
  );
  const days = [
    DayRangeItem(day: '2026-11-25', complete: true, marked: true),
  ];

  group('ServantMemberContent', () {
    testWidgets('a sent encouragement is announced to screen readers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServantMemberContent(
              person: person,
              summary: summary,
              lastSevenDays: days,
              medals: MedalFixtures.some,
              isSendingEncouragement: false,
              encouragementSent: true,
              onRefresh: () async {},
              onSendEncouragement: () {},
              onOpenMedals: () {},
              onOpenRule: () {},
              answers: const PersonAnswersHidden(),
              onRetryAnswers: () {},
              onOpenAnswers: () {},
              onDaySelected: (_) {},
              onCall: (_) {},
            ),
          ),
        ),
      );

      expect(
        tester.getSemantics(
          find
              .descendant(
                of: find.byKey(
                  ServantMemberContentKeys.encouragementSentBanner,
                ),
                matching: find.byType(Semantics),
              )
              .first,
        ),
        isSemantics(isLiveRegion: true),
      );
      handle.dispose();
    });

    testWidgets('without a way to encourage him there is no «ابعتله تشجيع»', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServantMemberContent(
              person: person,
              summary: summary,
              lastSevenDays: days,
              medals: MedalFixtures.some,
              isSendingEncouragement: false,
              encouragementSent: false,
              onRefresh: () async {},
              onOpenMedals: () {},
              onOpenRule: () {},
              answers: const PersonAnswersHidden(),
              onRetryAnswers: () {},
              onOpenAnswers: () {},
              onDaySelected: (_) {},
              onCall: (_) {},
            ),
          ),
        ),
      );

      expect(
        find.byKey(ServantMemberContentKeys.encourageButton),
        findsNothing,
      );
    });

    testWidgets('while an encouragement is on its way, sending again does '
        'nothing', (tester) async {
      int sends = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServantMemberContent(
              person: person,
              summary: summary,
              lastSevenDays: days,
              medals: MedalFixtures.some,
              isSendingEncouragement: true,
              encouragementSent: false,
              onRefresh: () async {},
              onSendEncouragement: () => sends++,
              onOpenMedals: () {},
              onOpenRule: () {},
              answers: const PersonAnswersHidden(),
              onRetryAnswers: () {},
              onOpenAnswers: () {},
              onDaySelected: (_) {},
              onCall: (_) {},
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(ServantMemberContentKeys.encourageButton));

      expect(sends, 0);
    });

    testWidgets("calling him dials Church Admin's number", (tester) async {
      final dialled = <String>[];
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServantMemberContent(
              person: person,
              summary: summary,
              lastSevenDays: days,
              medals: MedalFixtures.some,
              isSendingEncouragement: false,
              encouragementSent: false,
              onRefresh: () async {},
              onOpenMedals: () {},
              onOpenRule: () {},
              answers: const PersonAnswersHidden(),
              onRetryAnswers: () {},
              onOpenAnswers: () {},
              onDaySelected: (_) {},
              onCall: dialled.add,
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(ServantMemberContactCardKeys.callButton));

      expect(dialled, [person.phone]);
    });

    testWidgets('names his tree as his row in the class list does, though '
        'his summary sends it without a shape', (tester) async {
      const seedStage = ProgramTreeStageDef(
        stage: 1,
        name: 'seed',
        part: 1,
        parts: 2,
        fromCompleteDays: 1,
        enduresDays: 7,
      );
      final row = CohortMemberSummary.fromJson({
        'person_ref': person.personRef,
        'linked': true,
        'tree': {'stage': seedStage.stage, 'shape': seedStage.name},
      });
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberTile(member: row, person: person, onTap: () {}),
      );
      final rowName = tester
          .widget<Text>(
            find.descendant(
              of: find.byKey(ServantMemberTileKeys.treeFor(person.personRef)),
              matching: find.byKey(ServantMemberTreeStateKeys.label),
            ),
          )
          .textSpan
          ?.toPlainText();

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberContent(
          person: person,
          summary: PersonSummary.fromJson({
            'person_ref': person.personRef,
            'linked': true,
            'tree': {'stage': seedStage.stage},
          }),
          treeStages: const [seedStage],
          lastSevenDays: days,
          medals: MedalFixtures.some,
          isSendingEncouragement: false,
          encouragementSent: false,
          onRefresh: () async {},
          onOpenMedals: () {},
          onOpenRule: () {},
          answers: const PersonAnswersHidden(),
          onRetryAnswers: () {},
          onOpenAnswers: () {},
          onDaySelected: (_) {},
          onCall: (_) {},
        ),
      );

      expect(
        tester
            .widget<Text>(
              find
                  .descendant(
                    of: find.byKey(ServantMemberContentKeys.tree),
                    matching: find.byType(Text),
                  )
                  .first,
            )
            .data,
        rowName,
      );
    });

    testWidgets('at phone width his last seven days all show whole, the '
        'oldest too', (tester) async {
      tester.view
        ..physicalSize = const Size(360, 800)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final screen = Offset.zero & tester.view.physicalSize;
      final lastSevenDays = [
        for (int day = 19; day <= 25; day++)
          DayRangeItem(day: '2026-11-$day', complete: day.isOdd, marked: true),
      ];

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberContent(
          person: person,
          summary: summary,
          lastSevenDays: lastSevenDays,
          medals: MedalFixtures.some,
          isSendingEncouragement: false,
          encouragementSent: false,
          onRefresh: () async {},
          onOpenMedals: () {},
          onOpenRule: () {},
          answers: const PersonAnswersHidden(),
          onRetryAnswers: () {},
          onOpenAnswers: () {},
          onDaySelected: (_) {},
          onCall: (_) {},
        ),
      );

      Finder numberOf(DayRangeItem day) =>
          find.byKey(ServantWeekStripDayKeys.numberFor(day.day));
      bool showsWhole(Finder finder) {
        final rect = tester.getRect(finder);

        return screen.intersect(rect) == rect;
      }

      expect(
        [
          for (final day in lastSevenDays)
            if (!showsWhole(numberOf(day)) ||
                !showsWhole(
                  find.ancestor(
                    of: numberOf(day),
                    matching: find.byType(ServantWeekStripDay),
                  ),
                ))
              day.day,
        ],
        isEmpty,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('his medals card reads how many he earned of all and his '
        'next medal', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ServantMemberContent(
              person: person,
              summary: summary,
              lastSevenDays: days,
              medals: MedalFixtures.some,
              isSendingEncouragement: false,
              encouragementSent: false,
              onRefresh: () async {},
              onOpenMedals: () {},
              onOpenRule: () {},
              answers: const PersonAnswersHidden(),
              onRetryAnswers: () {},
              onOpenAnswers: () {},
              onDaySelected: (_) {},
              onCall: (_) {},
            ),
          ),
        ),
      );

      expect(
        tester
            .widget<Text>(find.byKey(ServantMemberContentKeys.medalsSummary))
            .data,
        MedalFixtures.some.summaryInWords,
      );
    });

    testWidgets('«قانونه الروحي» says where his rule comes from', (
      tester,
    ) async {
      const ruleSummary = 'من قانون فصل رابعة، وبندين زيادة';
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberContent(
          person: person,
          summary: summary,
          lastSevenDays: days,
          medals: MedalFixtures.some,
          isSendingEncouragement: false,
          encouragementSent: false,
          ruleSummary: ruleSummary,
          onRefresh: () async {},
          onOpenMedals: () {},
          onOpenRule: () {},
          answers: const PersonAnswersHidden(),
          onRetryAnswers: () {},
          onOpenAnswers: () {},
          onDaySelected: (_) {},
          onCall: (_) {},
        ),
      );

      expect(
        tester.widget<Text>(find.byKey(ServantMemberRuleCardKeys.summary)).data,
        ruleSummary,
      );
    });

    testWidgets('tapping «قانونه الروحي» opens his rule', (tester) async {
      int opened = 0;
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberContent(
          person: person,
          summary: summary,
          lastSevenDays: days,
          medals: MedalFixtures.some,
          isSendingEncouragement: false,
          encouragementSent: false,
          onRefresh: () async {},
          onOpenMedals: () {},
          onOpenRule: () => opened++,
          answers: const PersonAnswersHidden(),
          onRetryAnswers: () {},
          onOpenAnswers: () {},
          onDaySelected: (_) {},
          onCall: (_) {},
        ),
      );
      await tester.tap(find.byKey(ServantMemberRuleCardKeys.self));

      expect(opened, 1);
    });
  });
}
