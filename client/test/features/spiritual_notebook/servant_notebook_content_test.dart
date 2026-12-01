import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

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
  final dayView = DayView.fromJson(const {
    'day': selectedDay,
    'editable': true,
    'complete': false,
    'items': [
      {
        'key': 'prayer_prime',
        'type': 'check',
        'target': 1,
        'value': 0,
        'core': true,
      },
      {
        'key': 'bible_chapters',
        'type': 'count',
        'target': 3,
        'value': 1,
        'core': true,
      },
    ],
    'progress': {
      'streak': 5,
      'level': 2,
      'part': 1,
      'complete_days': 4,
      'days_needed': 7,
      'tree': {
        'shape': 'sapling',
        'thirst': {'state': 'watered', 'days_without_mark': 0},
      },
    },
  });

  group('ServantNotebookContent', () {
    testWidgets(
      'renders stats, week strip, check and count items, and header and sacrament action buttons',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantNotebookContent(
                profile: profile,
                state: ServantNotebookState(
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
            ),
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

        final countTileFinder = find.byKey(
          ServantNotebookScreenKeys.itemTileFor('bible_chapters'),
        );
        expect(countTileFinder, findsOneWidget);
        expect(
          find.descendant(
            of: countTileFinder,
            matching: find.byType(IconButton),
          ),
          findsNWidgets(2),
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

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantNotebookContent(
                profile: profile,
                state: ServantNotebookState(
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
            ),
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

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: ServantNotebookContent(
                profile: profile,
                state: ServantNotebookState(
                  selectedDay: selectedDay,
                  dayView: dayView,
                  weekDays: weekDays,
                  medals: medals,
                ),
                onRefresh: () async {},
                onOpenOwnRule: () => openedOwnRule = true,
                onOpenMedals: (_) {},
                onDaySelected: (_) {},
                onMarkItem: (itemKey, value) =>
                    markedCalls.add((itemKey, value)),
                onRecordCommunion: () => recordedCommunion = true,
                onRecordConfession: () => recordedConfession = true,
              ),
            ),
          ),
        );

        await tester.tap(
          find.byKey(ServantNotebookScreenKeys.itemTileFor('prayer_prime')),
        );
        await tester.pump();

        final countTileFinder = find.byKey(
          ServantNotebookScreenKeys.itemTileFor('bible_chapters'),
        );
        final incrementButtonFinder = find
            .descendant(
              of: countTileFinder,
              matching: find.byType(IconButton),
            )
            .last;
        await tester.tap(incrementButtonFinder);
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
