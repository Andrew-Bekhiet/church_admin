import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/pump_spiritual_notebook.dart';

void main() {
  const profile = CoreProfile(
    id: 'profile-1',
    displayName: 'مينا جرجس',
    role: 'servant',
    features: {'notebook'},
    pinProtected: false,
  );
  const selectedDay = '2026-12-01';
  const weekDays = [
    DayRangeItem(day: '2026-11-29', complete: true, marked: true),
    DayRangeItem(day: '2026-11-30', complete: false, marked: true),
    DayRangeItem(day: selectedDay, complete: false, marked: false),
  ];
  const medals = MedalCollection(earned: [], locked: []);
  const dayView = DayView(
    day: selectedDay,
    editable: true,
    complete: false,
    items: [
      DayItem(
        key: 'prayer_prime',
        type: 'check',
        target: 1,
        value: 0,
        core: true,
      ),
      DayItem(
        key: 'bible_chapters',
        type: 'count',
        target: 3,
        value: 1,
        core: true,
      ),
    ],
    progress: ProgressSnapshot(
      streak: 5,
      longestStreak: 0,
      level: 2,
      part: 1,
      completeDays: 4,
      daysNeeded: 7,
      tree: TreeSnapshot(
        stage: 0,
        shape: 'sapling',
        daysOnTree: 0,
        thirst: TreeThirst(level: 0, state: TreeThirstState.watered),
        thirsty: false,
        dead: false,
      ),
    ),
  );

  group('ServantNotebookContent', () {
    testWidgets(
      'renders stats, week strip, check and count items, and header and sacrament action buttons',
      (tester) async {
        await pumpSpiritualNotebookApp(
          tester,
          ServantNotebookContent(
            profile: profile,
            state: const ServantNotebookState(
              selectedDay: selectedDay,
              dayView: dayView,
              weekDays: weekDays,
              medals: medals,
            ),
            onRefresh: () async {},
            onOpenOwnRule: () {},
            onOpenMedals: (_) {},
            onDaySelected: (_) {},
            onMarkItem: (_, _) {},
            onRecordCommunion: () {},
            onRecordConfession: () {},
          ),
        );

        expect(find.byType(ServantStatCard), findsNWidgets(3));
        expect(find.byType(ServantWeekStrip), findsOneWidget);
        expect(
          find.byKey(ServantNotebookScreenKeys.ownRuleButton),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantNotebookScreenKeys.medalsButton),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantNotebookScreenKeys.itemTileFor('prayer_prime')),
          findsOneWidget,
        );
        expect(
          tester.widget(
            find.byKey(ServantNotebookScreenKeys.itemTileFor('prayer_prime')),
          ),
          isA<CheckboxListTile>(),
        );

        expect(
          find.byKey(ServantNotebookScreenKeys.itemTileFor('bible_chapters')),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantNotebookDayCardKeys.decrementFor('bible_chapters')),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantNotebookDayCardKeys.incrementFor('bible_chapters')),
          findsOneWidget,
        );

        await tester.scrollUntilVisible(
          find.byKey(ServantNotebookScreenKeys.communionButton),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.byKey(ServantNotebookScreenKeys.communionButton),
          findsOneWidget,
        );
        expect(
          find.byKey(ServantNotebookScreenKeys.confessionButton),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'displays live-region offline queue banner when queuedMarksCount is positive',
      (tester) async {
        final handle = tester.ensureSemantics();

        await pumpSpiritualNotebookApp(
          tester,
          ServantNotebookContent(
            profile: profile,
            state: const ServantNotebookState(
              selectedDay: selectedDay,
              dayView: dayView,
              weekDays: weekDays,
              queuedMarksCount: 2,
            ),
            onRefresh: () async {},
            onOpenOwnRule: () {},
            onOpenMedals: (_) {},
            onDaySelected: (_) {},
            onMarkItem: (_, _) {},
            onRecordCommunion: () {},
            onRecordConfession: () {},
          ),
        );

        final bannerFinder = find.byKey(
          ServantNotebookScreenKeys.offlineQueueBanner,
        );
        expect(bannerFinder, findsOneWidget);
        expect(
          tester.getSemantics(
            find
                .descendant(
                  of: bannerFinder,
                  matching: find.byType(Semantics),
                )
                .first,
          ),
          isSemantics(isLiveRegion: true),
        );

        handle.dispose();
      },
    );

    testWidgets(
      'triggers mark, own rule, communion, and confession callbacks on user interactions',
      (tester) async {
        final markedCalls = <(String, int)>[];
        bool openedOwnRule = false;
        bool recordedCommunion = false;
        bool recordedConfession = false;

        await pumpSpiritualNotebookApp(
          tester,
          ServantNotebookContent(
            profile: profile,
            state: const ServantNotebookState(
              selectedDay: selectedDay,
              dayView: dayView,
              weekDays: weekDays,
              medals: medals,
            ),
            onRefresh: () async {},
            onOpenOwnRule: () => openedOwnRule = true,
            onOpenMedals: (_) {},
            onDaySelected: (_) {},
            onMarkItem: (itemKey, value) => markedCalls.add((itemKey, value)),
            onRecordCommunion: () => recordedCommunion = true,
            onRecordConfession: () => recordedConfession = true,
          ),
        );

        await tester.tap(
          find.byKey(ServantNotebookScreenKeys.itemTileFor('prayer_prime')),
        );
        await tester.pump();

        await tester.tap(
          find.byKey(ServantNotebookDayCardKeys.incrementFor('bible_chapters')),
        );
        await tester.pump();

        await tester.tap(find.byKey(ServantNotebookScreenKeys.ownRuleButton));
        await tester.pump();

        await tester.scrollUntilVisible(
          find.byKey(ServantNotebookScreenKeys.communionButton),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(ServantNotebookScreenKeys.communionButton));
        await tester.pump();

        await tester.tap(
          find.byKey(ServantNotebookScreenKeys.confessionButton),
        );
        await tester.pump();

        expect(markedCalls, [('prayer_prime', 1), ('bible_chapters', 2)]);
        expect(openedOwnRule, isTrue);
        expect(recordedCommunion, isTrue);
        expect(recordedConfession, isTrue);
      },
    );
  });
}
