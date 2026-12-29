import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/medal_collection_in_words.dart';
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

  group('ServantMemberContent', () {
    testWidgets('his medals card reads how many he earned of all and his '
        'next medal', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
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
        ),
      );

      expect(
        tester
            .widget<Text>(find.byKey(ServantMemberContentKeys.medalsSummary))
            .data,
        MedalFixtures.some.summaryIn(t),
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
