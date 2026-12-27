import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_account_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_feature.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_servant_permission.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/follower_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/inbox_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/item_reminder.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/notification_pref.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_streak_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/screens/servant_member_medals_screen.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_account_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_item_reminders_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_progress_sheet.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_weekday_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip_day.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/digit_dots.dart';
import '../../support/latin_digits.dart';
import '../../support/medal_fixtures.dart';
import '../../support/pump_spiritual_notebook.dart';

void main() {
  group('The notebook writes every number in Arabic-Indic digits', () {
    testWidgets('on «شجرتي ومستوايا»', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        SingleChildScrollView(
          child: ServantProgressSheet(
            progress: ProgressSnapshot(
              streak: 2,
              longestStreak: 2,
              level: 1,
              part: 1,
              completeDays: 2,
              daysNeeded: 120,
              tree: TreeSnapshot(
                stage: 1,
                shape: 'seed',
                daysOnTree: 2,
                thirst: TreeThirst(
                  level: 1,
                  state: TreeThirstState.thirsty,
                  diesAt: DateTime.utc(2026, 12, 9, 10),
                ),
                thirsty: true,
                dead: false,
              ),
            ),
            streak: const ProgramStreakDef(
              countedItems: ['prayer_prime'],
              firstMilestones: [5],
              milestoneEvery: 10,
            ),
          ),
        ),
      );

      expect(
        LatinDigits.textsUnder(tester, find.byType(ServantProgressSheet)),
        isEmpty,
      );
      expect(
        DigitDots.textsUnder(tester, find.byType(ServantProgressSheet)),
        isEmpty,
      );
    });

    testWidgets('on «أوسمتي»', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const ServantMemberMedalsScreen(
          title: 'أوسمتي',
          medals: MedalFixtures.some,
        ),
      );

      expect(
        LatinDigits.textsUnder(tester, find.byType(ServantMemberMedalsScreen)),
        isEmpty,
      );
      expect(
        DigitDots.textsUnder(tester, find.byType(ServantMemberMedalsScreen)),
        isEmpty,
      );
    });

    testWidgets('on «قانوني»', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        const SingleChildScrollView(
          child: Column(
            children: [
              ServantRuleHeader(
                displayName: 'مينا',
                rule: RuleView(
                  source: RuleSource.personal,
                  setByKind: 'account',
                  effectiveDate: '2026-11-21',
                  weekdays: [],
                  offeredItems: [],
                  upcoming: RuleView(
                    source: RuleSource.personal,
                    setByKind: 'account',
                    effectiveDate: '2026-12-14',
                    weekdays: [],
                    offeredItems: [],
                  ),
                ),
                ownRule: true,
              ),
              ServantRuleReadOnlyView(
                weekdays: [
                  RuleWeekday(
                    weekday: 0,
                    items: [
                      RuleItem(
                        key: 'jesus_prayer',
                        type: CoreItemType.count,
                        target: 50,
                        core: false,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      expect(LatinDigits.textsUnder(tester, find.byType(Column)), isEmpty);
    });

    testWidgets('on «حسابي»', (tester) async {
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantAccountContent(
          showsWhoReadsAnswers: false,
          profile: const CoreProfile(
            id: 'profile-1',
            displayName: 'مينا',
            role: CoreProfileRole.self,
            features: {CoreFeature.notebook},
            pinProtected: false,
          ),
          state: ServantAccountLoaded(
            followers: [
              FollowerView(
                name: 'أبونا يوحنا',
                role: FollowerRole.priest,
                permissions: const [CoreServantPermission.view],
                lastViewedAt: DateTime.utc(2026, 11, 30, 15, 24),
              ),
            ],
            inbox: const InboxPage(items: [], unreadCount: 12),
            prefs: const [
              NotificationPref(
                kind: 'tree_reminder',
                enabled: true,
                time: '20:00',
              ),
            ],
            itemReminders: const [
              ItemReminder(
                key: 'prayer_prime',
                enabled: true,
                defaultTime: '07:00',
              ),
            ],
          ),
          onRefresh: () async {},
          onGenerateClaimCode: () {},
          onInboxItemTap: (_) {},
          onLoadMoreInbox: () {},
          onSetPrefEnabled: (_, _) {},
          onSetItemReminderEnabled: (_, _) {},
        ),
      );
      await tester.scrollUntilVisible(
        find.byKey(ServantItemRemindersCardKeys.reminderFor('prayer_prime')),
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(
        LatinDigits.textsUnder(tester, find.byType(ServantAccountContent)),
        isEmpty,
      );
    });

    testWidgets('in the week', (tester) async {
      const days = [
        DayRangeItem(day: '2026-12-07', complete: true, marked: true),
        DayRangeItem(day: '2026-12-08', complete: false, marked: false),
      ];
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantWeekStrip(days: days, onDaySelected: (_) {}),
      );

      expect(
        [
          for (final day in days)
            tester
                .widget<Text>(
                  find.byKey(ServantWeekStripDayKeys.numberFor(day.day)),
                )
                .data,
        ],
        [7.inArabicDigits, 8.inArabicDigits],
      );
    });

    testWidgets('in the days of the week a screen reader reads', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      const days = [
        DayRangeItem(day: '2026-12-07', complete: true, marked: true),
        DayRangeItem(day: '2026-12-08', complete: false, marked: false),
      ];
      await SpiritualNotebookTestApp.pump(
        tester,
        ServantWeekStrip(days: days, onDaySelected: (_) {}),
      );

      expect(
        [
          for (final day in days)
            tester
                .getSemantics(find.byKey(ServantWeekStripKeys.dayFor(day.day)))
                .label,
        ],
        everyElement(isNot(contains(RegExp('[0-9]')))),
      );
      semantics.dispose();
    });
  });
}
