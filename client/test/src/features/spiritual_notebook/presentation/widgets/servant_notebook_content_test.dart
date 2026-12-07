import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const profile = CoreProfile(
    id: 'profile-1',
    displayName: 'مينا جرجس',
    role: CoreProfileRole.self,
    features: {CoreFeature.notebook},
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
        type: CoreItemType.check,
        target: 1,
        value: 0,
        core: true,
      ),
      DayItem(
        key: 'bible_chapters',
        type: CoreItemType.count,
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
        await SpiritualNotebookTestApp.pump(
          tester,
          ServantNotebookContent(
            profile: profile,
            state: const ServantNotebookLoaded(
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

        for (final stat in [
          ServantNotebookScreenKeys.streakStat,
          ServantNotebookScreenKeys.levelStat,
          ServantNotebookScreenKeys.treeStat,
          ServantNotebookScreenKeys.weekStrip,
        ]) {
          expect(find.byKey(stat), findsOneWidget);
        }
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

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantNotebookContent(
            profile: profile,
            state: const ServantNotebookLoaded(
              selectedDay: selectedDay,
              dayView: dayView,
              weekDays: weekDays,
              medals: medals,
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
      'ticking a check item sends 1 and the plus button sends the count plus '
      'one',
      (tester) async {
        const check = DayItem(
          key: 'prayer_prime',
          type: CoreItemType.check,
          target: 1,
          value: 0,
          core: true,
        );
        const counted = DayItem(
          key: 'bible',
          type: CoreItemType.count,
          target: 3,
          value: 1,
          core: true,
        );
        final markedCalls = <(String, int)>[];

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantNotebookContent(
            profile: profile,
            state: ServantNotebookLoaded(
              selectedDay: selectedDay,
              dayView: DayView(
                day: selectedDay,
                editable: true,
                complete: false,
                items: const [check, counted],
                progress: dayView.progress,
              ),
              weekDays: weekDays,
              medals: medals,
            ),
            onRefresh: () async {},
            onOpenOwnRule: () {},
            onOpenMedals: (_) {},
            onDaySelected: (_) {},
            onMarkItem: (itemKey, value) => markedCalls.add((itemKey, value)),
            onRecordCommunion: () {},
            onRecordConfession: () {},
          ),
        );

        await tester.tap(
          find.byKey(ServantNotebookScreenKeys.itemTileFor(check.key)),
        );
        await tester.tap(
          find.byKey(ServantNotebookDayCardKeys.incrementFor(counted.key)),
        );
        await tester.pump();

        expect(markedCalls, [
          (check.key, check.target),
          (counted.key, counted.value + 1),
        ]);
      },
    );

    testWidgets(
      'own rule, communion and confession buttons call their callbacks',
      (tester) async {
        bool openedOwnRule = false;
        bool recordedCommunion = false;
        bool recordedConfession = false;

        await SpiritualNotebookTestApp.pump(
          tester,
          ServantNotebookContent(
            profile: profile,
            state: const ServantNotebookLoaded(
              selectedDay: selectedDay,
              dayView: dayView,
              weekDays: weekDays,
              medals: medals,
            ),
            onRefresh: () async {},
            onOpenOwnRule: () => openedOwnRule = true,
            onOpenMedals: (_) {},
            onDaySelected: (_) {},
            onMarkItem: (_, _) {},
            onRecordCommunion: () => recordedCommunion = true,
            onRecordConfession: () => recordedConfession = true,
          ),
        );

        await tester.tap(find.byKey(ServantNotebookScreenKeys.ownRuleButton));
        await tester.scrollUntilVisible(
          find.byKey(ServantNotebookScreenKeys.communionButton),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.byKey(ServantNotebookScreenKeys.communionButton));
        await tester.tap(
          find.byKey(ServantNotebookScreenKeys.confessionButton),
        );
        await tester.pump();

        expect(openedOwnRule, isTrue);
        expect(recordedCommunion, isTrue);
        expect(recordedConfession, isTrue);
      },
    );

    testWidgets('the level card shows the program name of the level', (
      tester,
    ) async {
      const levelName = 'المستوى التاني';

      await SpiritualNotebookTestApp.pump(
        tester,
        ServantNotebookContent(
          profile: profile,
          state: const ServantNotebookLoaded(
            selectedDay: selectedDay,
            dayView: dayView,
            weekDays: weekDays,
            medals: medals,
          ),
          levelName: levelName,
          onRefresh: () async {},
          onOpenOwnRule: () {},
          onOpenMedals: (_) {},
          onDaySelected: (_) {},
          onMarkItem: (_, _) {},
          onRecordCommunion: () {},
          onRecordConfession: () {},
        ),
      );

      final value = tester.widget<Text>(
        find.descendant(
          of: find.byKey(ServantNotebookScreenKeys.levelStat),
          matching: find.byKey(ServantStatCardKeys.value),
        ),
      );
      expect(value.data, levelName);
    });
  });
}
