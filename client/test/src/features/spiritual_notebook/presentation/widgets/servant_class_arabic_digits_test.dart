import 'package:church_admin/src/core/l10n/strings.g.dart';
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
import 'package:church_admin/src/features/spiritual_notebook/domain/models/level_and_part.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/person_summary.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_levels_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/servant_cohort_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_view_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_cohort_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_leaderboard_board.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_level_dialog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_member_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/digit_dots.dart';
import '../../support/latin_digits.dart';
import '../../support/medal_fixtures.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  const classCohort = CoreCohort(
    id: 'cohort-1',
    ref: 'cls:class-1',
    name: 'فصل رابعة',
    kind: CoreCohortKind.classCohort,
    deleted: false,
  );
  const thirtyItem = RuleItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 30,
    core: false,
  );
  const rule = RuleView(
    source: RuleSource.personal,
    setByKind: 'servant',
    setByName: 'أبونا مينا',
    effectiveDate: '2026-11-21',
    weekdays: [
      RuleWeekday(weekday: 0, items: [thirtyItem]),
    ],
    offeredItems: [thirtyItem],
    upcoming: RuleView(
      source: RuleSource.personal,
      setByKind: 'servant',
      effectiveDate: '2026-12-14',
      weekdays: [],
      offeredItems: [],
    ),
  );

  final followUpSummary = CohortSummary.fromJson(const {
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
      },
      {
        'person_ref': 'person-2',
        'linked': true,
        'complete_days_7d': 3,
        'needs_encouragement': true,
      },
      {
        'person_ref': 'person-3',
        'linked': true,
        'streak': 12,
        'tree': {
          'stage': 3,
          'shape': 'sprout',
          'thirsty_since': '2026-11-27T22:00:00.000Z',
        },
        'tree_thirst_state': 'last_day',
      },
    ],
  });

  Future<void> pumpTall(WidgetTester tester, Widget child) {
    tester.view
      ..physicalSize = const Size(400, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    return SpiritualNotebookTestApp.pump(tester, child);
  }

  Future<void> pumpFollowUp(WidgetTester tester) => pumpTall(
    tester,
    ServantCohortContent(
      cohort: classCohort,
      state: ServantCohortLoaded(
        cohortId: classCohort.id,
        summary: followUpSummary,
        directory: {
          for (final member in followUpSummary.items)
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
  );

  // A class's full rule, named with a digit, and three items another rule
  // adds on top.
  final ruleWithAddedItems = RuleView(
    source: RuleSource.program,
    setByKind: 'program',
    fullRuleSource: const ItemSource(
      kind: RuleSource.cohort,
      cohortId: 'cohort-4',
      cohortName: 'فصل ٤',
      ruleId: 'rule-0',
      setByName: 'مينا عادل',
    ),
    offeredItems: const [],
    weekdays: [
      RuleWeekday(
        weekday: 0,
        items: [
          for (final key in ['c_00000001', 'c_00000002', 'c_00000003'])
            RuleItem(
              key: key,
              type: CoreItemType.check,
              target: 1,
              core: false,
              source: const ItemSource(
                kind: RuleSource.cohort,
                cohortId: 'cohort-4',
                cohortName: 'فصل ٤',
                ruleId: 'rule-1',
              ),
            ),
        ],
      ),
    ],
  );

  Future<void> pumpMemberPage(WidgetTester tester) => pumpTall(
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
        lastConfession: '2026-10-30',
      ),
      lastSevenDays: const [
        DayRangeItem(day: '2026-11-25', complete: true, marked: true),
      ],
      medals: MedalFixtures.some,
      isSendingEncouragement: false,
      encouragementSent: false,
      ruleSummary: ruleWithAddedItems.summaryIn(t),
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

  group('The class follow-up writes every number in Arabic-Indic digits', () {
    testWidgets('on «المتابعة»', (tester) async {
      await pumpFollowUp(tester);

      expect(
        LatinDigits.textsUnder(tester, find.byType(ServantCohortContent)),
        isEmpty,
      );
    });

    testWidgets("on a member's page", (tester) async {
      await pumpMemberPage(tester);

      expect(
        LatinDigits.textsUnder(tester, find.byType(ServantMemberContent)),
        isEmpty,
      );
    });

    for (final canSetRule in [true, false]) {
      testWidgets("on a member's rule (${canSetRule ? 'editor' : 'read'})", (
        tester,
      ) async {
        await pumpTall(
          tester,
          ServantMemberRuleView(
            state: ServantMemberRuleLoaded(
              today: const CairoDay(year: 2026, month: 12, day: 1),
              rule: rule,
              canSetRule: canSetRule,
            ),
            displayName: 'ماركو مينا',
          ),
        );

        expect(
          LatinDigits.textsUnder(tester, find.byType(ServantMemberRuleView)),
          isEmpty,
        );
      });
    }

    testWidgets('on the points board', (tester) async {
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
      );

      expect(
        LatinDigits.textsUnder(tester, find.byType(ServantLeaderboardBoard)),
        isEmpty,
      );
    });

    testWidgets('in the level dialog', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        Builder(
          builder: (context) => FilledButton(
            onPressed: () => ServantLevelDialog.show(
              context,
              levels: const ProgramLevelsDef(
                count: 4,
                partsPerLevel: 2,
                daysPerPart: 120,
                names: [],
              ),
              current: const LevelAndPart(level: 3, part: 2),
            ),
            child: const Text('open'),
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();

      expect(
        LatinDigits.textsUnder(tester, find.byType(ServantLevelDialog)),
        isEmpty,
      );
    });
  });

  group('The class follow-up keeps «·» away from every number', () {
    testWidgets("on «فصلي»'s header", (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantCohortHeader(cohort: classCohort, memberCount: 4),
      );

      expect(
        DigitDots.textsUnder(tester, find.byType(ServantCohortHeader)),
        isEmpty,
      );
    });

    testWidgets("on each member's row of «المتابعة»", (tester) async {
      await pumpFollowUp(tester);

      expect(
        DigitDots.textsUnder(tester, find.byType(ServantMemberTile)),
        isEmpty,
      );
    });

    testWidgets("on a member's page", (tester) async {
      await pumpMemberPage(tester);

      expect(
        DigitDots.textsUnder(tester, find.byType(ServantMemberContent)),
        isEmpty,
      );
    });
  });
}
