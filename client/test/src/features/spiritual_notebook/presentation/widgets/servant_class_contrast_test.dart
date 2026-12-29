import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_cohort_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_member_rule_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_data.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_parts.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/leaderboard_period.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/reading_spec.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_leaderboard_board.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tile.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_seven_day_strip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../contrast_ratio.dart';
import '../../support/medal_fixtures.dart';
import '../../support/notebook_contrast.dart';
import '../../support/pump_spiritual_notebook.dart';
import '../../support/readable_text.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  final summary = CohortSummary.fromJson(const {
    'cohort_id': 'cohort-1',
    'day': '2026-12-01',
    'items': [
      {
        'person_ref': 'person-1',
        'linked': true,
        'marked_today': true,
        'complete_days_7d': 6,
        'days_7d': [true, true, true, false, true, true, true],
        'streak': 25,
        'level': 3,
        'tree': {'stage': 3, 'shape': 'sprout'},
        'tree_thirst_state': 'watered',
      },
      {
        'person_ref': 'person-2',
        'linked': true,
        'complete_days_7d': 3,
        'needs_encouragement': true,
        'tree': {
          'stage': 2,
          'shape': 'seed',
          'thirsty_since': '2026-11-29T22:00:00.000Z',
        },
        'tree_thirst_state': 'thirsty',
      },
      {'person_ref': 'person-3', 'linked': false},
    ],
  });

  void useATallView(WidgetTester tester) {
    tester.view
      ..physicalSize = const Size(400, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  for (final dark in [false, true]) {
    final theme = dark ? 'dark' : 'light';

    testWidgets('every line of «المتابعة» reads on its card ($theme)', (
      tester,
    ) async {
      useATallView(tester);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: ServantCohortLoaded(
            cohortId: classCohort.id,
            summary: summary,
            directory: {
              for (final member in summary.items)
                member.personRef: ResolvedPersonInfo(
                  personRef: member.personRef,
                  displayName: 'مينا عادل',
                ),
            },
            filter: ServantCohortFilter.all,
          ),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
          onEncourageAll: () {},
          onOpenLeaderboard: () {},
        ),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      expect(
        ReadableText.unreadableUnder(
          tester,
          find.byType(ServantCohortContent),
        ),
        isEmpty,
      );
    });

    testWidgets(
      '«شجّع المحتاجين» stands out from the page and reads ($theme)',
      (
        tester,
      ) async {
        useATallView(tester);
        final appTheme = NotebookContrast.appTheme(dark: dark);

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantCohortContent(
            cohort: classCohort,
            state: ServantCohortLoaded(
              cohortId: classCohort.id,
              summary: summary,
              directory: const {},
              filter: ServantCohortFilter.all,
            ),
            onRefresh: () async {},
            onFilterSelected: (_) {},
            onMemberTap: (_) {},
            onEncourageAll: () {},
          ),
          theme: appTheme,
        );

        final label = find.descendant(
          of: find.byKey(ServantCohortContentKeys.encourageAllButton),
          matching: find.byType(Text),
        );
        final button = NotebookContrast.surfaceUnder(tester, label);
        expect(
          button.contrastAgainst(appTheme.scaffoldBackgroundColor),
          greaterThanOrEqualTo(NotebookContrast.forGraphics),
          reason: 'the button on the page',
        );
        expect(
          NotebookContrast.textColorOf(tester, label).contrastAgainst(button),
          greaterThanOrEqualTo(ContrastRatio.readableTextRatio),
          reason: 'its label',
        );
      },
    );

    for (final canSetRule in [true, false]) {
      testWidgets("every line of a member's rule reads on its card ($theme, "
          "${canSetRule ? 'editor' : 'read'})", (tester) async {
        useATallView(tester);
        const item = RuleItem(
          key: 'jesus_prayer',
          type: CoreItemType.count,
          target: 30,
          core: false,
        );
        // His class's rule adds it: beside the editor it shows apart, read
        // only it shows in its weekday, with where it comes from.
        final classItem = RuleItem(
          key: 'r_0000abcd',
          type: CoreItemType.count,
          target: 1,
          core: false,
          reading: const ReadingSpec(
            book: 'ACT',
            bookName: 'أعمال الرسل',
            fromChapter: 1,
            toChapter: 28,
          ),
          source: ItemSource(
            kind: RuleSource.cohort,
            cohortId: classCohort.id,
            cohortName: classCohort.name,
            ruleId: 'rule-1',
            setByName: 'بيشوي سمير',
          ),
        );

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantMemberRuleView(
            state: ServantMemberRuleLoaded(
              today: const CairoDay(year: 2026, month: 12, day: 1),
              rule: RuleView(
                source: RuleSource.personal,
                setByKind: 'account',
                setByName: 'أبونا مينا',
                effectiveDate: '2026-11-21',
                weekdays: [
                  RuleWeekday(weekday: 0, items: [item, classItem]),
                ],
                offeredItems: const [item],
                upcoming: const RuleView(
                  source: RuleSource.personal,
                  setByKind: 'account',
                  effectiveDate: '2026-12-14',
                  weekdays: [],
                  offeredItems: [],
                ),
              ),
              canSetRule: canSetRule,
            ),
            displayName: 'ماركو مينا',
            knownCohorts: const [classCohort],
          ),
          theme: NotebookContrast.appTheme(dark: dark),
        );

        expect(
          ReadableText.unreadableUnder(
            tester,
            find.byType(ServantMemberRuleView),
          ),
          isEmpty,
        );
      });
    }

    testWidgets('every line of the points board reads on its card ($theme)', (
      tester,
    ) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: ServantLeaderboardBoard(
            data: LeaderboardData(
              period: LeaderboardPeriod.year,
              studyYears: const [4],
              items: [
                for (int rank = 1; rank <= 4; rank++)
                  LeaderboardEntry(
                    rank: rank,
                    name: 'مخدوم',
                    points: 120 - rank,
                    me: false,
                    parts: LeaderboardParts.fromJson(const {}),
                  ),
              ],
            ),
            onEntryTap: (_) {},
          ),
        ),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      expect(
        ReadableText.unreadableUnder(
          tester,
          find.byType(ServantLeaderboardBoard),
        ),
        isEmpty,
      );
    });

    testWidgets("a member's seven days show on his card ($theme)", (
      tester,
    ) async {
      useATallView(tester);
      final member = summary.items.first;

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantCohortContent(
          cohort: classCohort,
          state: ServantCohortLoaded(
            cohortId: classCohort.id,
            summary: summary,
            directory: const {},
            filter: ServantCohortFilter.all,
          ),
          onRefresh: () async {},
          onFilterSelected: (_) {},
          onMemberTap: (_) {},
        ),
        theme: NotebookContrast.appTheme(dark: dark),
      );

      for (final (index, complete) in member.lastDays.indexed) {
        final cell = find.descendant(
          of: find.byKey(ServantMemberTileKeys.lastDaysFor(member.personRef)),
          matching: find.byKey(ServantSevenDayStripKeys.cellFor(index)),
        );
        final decoration =
            tester.widget<DecoratedBox>(cell).decoration as BoxDecoration;
        final drawn = complete
            ? decoration.color
            : decoration.border?.top.color;
        expect(
          drawn?.contrastAgainst(NotebookContrast.surfaceUnder(tester, cell)),
          greaterThanOrEqualTo(NotebookContrast.forGraphics),
          reason: 'day $index',
        );
      }
    });

    testWidgets("every line of a member's page reads on its card ($theme)", (
      tester,
    ) async {
      useATallView(tester);

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantMemberContent(
          person: const ResolvedPersonInfo(
            personRef: 'person-1',
            displayName: 'ماركو مينا',
            phone: '01200000000',
            birthDate: '2012-05-01',
          ),
          summary: const PersonSummary(
            personRef: 'person-1',
            linked: true,
            needsEncouragement: false,
            level: 3,
            part: 2,
            streak: 19,
            medals: 14,
            completeDaysLast7: 5,
            lastCommunion: '2026-11-15',
          ),
          lastSevenDays: const [
            DayRangeItem(day: '2026-11-25', complete: true, marked: true),
          ],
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
        theme: NotebookContrast.appTheme(dark: dark),
      );

      expect(
        ReadableText.unreadableUnder(
          tester,
          find.byType(ServantMemberContent),
        ),
        isEmpty,
      );
    });
  }
}

/// Every text under a widget against the colour it is drawn on: the nearest
/// box above it that paints one (a card, a tree chip, a banner), blended
/// over what is under it when that colour is see-through. Buttons and
/// filter chips take the app theme's colours, the same on every screen, and
/// are left to it.
