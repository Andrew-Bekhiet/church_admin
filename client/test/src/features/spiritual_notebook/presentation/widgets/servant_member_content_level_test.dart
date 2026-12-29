import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_rule_card.dart';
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

  group('ServantMemberContent and his level', () {
    testWidgets(
      'the page reads from his tree to his days, his rule, his level, '
      'his medals, his contact and what stays private',
      (tester) async {
        tester.view
          ..physicalSize = const Size(800, 3000)
          ..devicePixelRatio = 1;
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
            onSendEncouragement: () {},
            onOpenMedals: () {},
            onOpenRule: () {},
            answers: const PersonAnswersHidden(),
            onRetryAnswers: () {},
            onOpenAnswers: () {},
            onDaySelected: (_) {},
            onCall: (_) {},
          ),
        );

        final tops = [
          for (final key in [
            ServantMemberContentKeys.tree,
            ServantMemberContentKeys.stats,
            ServantMemberContentKeys.encourageButton,
            ServantMemberContentKeys.lastSevenDays,
            ServantMemberRuleCardKeys.self,
            ServantLevelCardKeys.self,
            ServantMemberContentKeys.medalsTile,
            ServantMemberContentKeys.contact,
            ServantMemberContentKeys.privacyLine,
          ])
            tester.getTopLeft(find.byKey(key)).dy,
        ];
        expect(tops, [...tops]..sort());
      },
    );

    testWidgets('while his level is being saved no encouragement is started', (
      tester,
    ) async {
      int sends = 0;

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberContent(
          person: person,
          summary: summary,
          lastSevenDays: days,
          medals: MedalFixtures.some,
          isSendingEncouragement: false,
          encouragementSent: false,
          isSavingLevel: true,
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
      );
      await tester.tap(find.byKey(ServantMemberContentKeys.encourageButton));

      expect(sends, 0);
    });

    testWidgets('while an encouragement is on its way his level is not '
        'edited', (tester) async {
      int edits = 0;
      tester.view
        ..physicalSize = const Size(800, 2400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberContent(
          person: person,
          summary: summary,
          lastSevenDays: days,
          medals: MedalFixtures.some,
          isSendingEncouragement: true,
          encouragementSent: false,
          onEditLevel: () => edits++,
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
      await tester.tap(find.byKey(ServantLevelCardKeys.edit));

      expect(edits, 0);
    });
  });
}
