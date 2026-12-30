import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/progress_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/sacrament_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_snapshot.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_thirst_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_content.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_day_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_notebook_header.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_offline_queue_banner.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_prayer_buttons.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_ring_counter.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_sacrament_buttons.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_water_today.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_week_strip.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/pump_spiritual_notebook.dart';

void main() {
  const selectedDay = '2026-12-01';
  const today = CairoDay(year: 2026, month: 12, day: 1);
  const weekDays = [
    DayRangeItem(day: '2026-11-29', complete: true, marked: true),
    DayRangeItem(day: '2026-11-30', complete: false, marked: true),
    DayRangeItem(day: selectedDay, complete: false, marked: false),
  ];
  const prime = DayItem(
    key: 'prayer_prime',
    type: CoreItemType.check,
    target: 1,
    value: 0,
    core: true,
  );
  const bible = DayItem(
    key: 'bible',
    type: CoreItemType.count,
    target: 2,
    value: 1,
    core: true,
  );
  const compline = DayItem(
    key: 'prayer_compline',
    type: CoreItemType.check,
    target: 1,
    value: 1,
    core: true,
  );
  const jesusPrayer = DayItem(
    key: 'jesus_prayer',
    type: CoreItemType.count,
    target: 50,
    value: 30,
    core: false,
  );
  const terce = DayItem(
    key: 'prayer_terce',
    type: CoreItemType.check,
    target: 1,
    value: 0,
    core: false,
  );
  const progress = ProgressSnapshot(
    streak: 5,
    longestStreak: 0,
    level: 2,
    part: 1,
    completeDays: 4,
    daysNeeded: 7,
    tree: TreeSnapshot(
      stage: 9,
      shape: 'young_tree',
      daysOnTree: 0,
      thirst: TreeThirst(level: 0, state: TreeThirstState.watered),
      thirsty: false,
      dead: false,
    ),
  );
  const tree = TreeInput(stage: TreeStage.young, thirst: Thirst.watered);

  DayView dayOf({bool editable = true}) => DayView(
    day: selectedDay,
    editable: editable,
    complete: false,
    items: const [prime, bible, compline, jesusPrayer, terce],
    progress: progress,
  );

  Future<List<(String, int)>> pumpContent(
    WidgetTester tester, {
    DayView? dayView,
    int queuedMarksCount = 0,
    CairoDay shownOn = today,
    ValueChanged<SacramentKind>? onRecordSacrament,
    ValueChanged<String>? onLoadDay,
    List<DayRangeItem> week = weekDays,
    double width = 800,
  }) async {
    final marks = <(String, int)>[];
    tester.view
      ..physicalSize = Size(width, 2400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await SpiritualNotebookTestApp.pump(
      tester,
      ServantNotebookContent(
        state: ServantNotebookLoaded(
          selectedDay: selectedDay,
          dayView: dayView ?? dayOf(),
          weekDays: week,
          today: shownOn,
          queuedMarksCount: queuedMarksCount,
        ),
        tree: tree,
        levelName: 'المستوى التاني',
        onLoadDay: (day) async => onLoadDay?.call(day),
        onMarkItem: (itemKey, value) => marks.add((itemKey, value)),
        onRecordSacrament: onRecordSacrament ?? (_) {},
      ),
      disableAnimations: true,
    );

    return marks;
  }

  Finder counterButton(String itemKey, Key button) => find.descendant(
    of: find.byKey(ServantNotebookDaySectionKeys.counterFor(itemKey)),
    matching: find.byKey(button),
  );

  group('ServantNotebookContent', () {
    testWidgets('draws the tree it is given on top', (tester) async {
      await pumpContent(tester);

      final drawn = tester.widget<LivingTree>(
        find.descendant(
          of: find.byKey(ServantNotebookHeaderKeys.tree),
          matching: find.byType(LivingTree),
        ),
      );
      expect((drawn.stage, drawn.thirst), (tree.stage, tree.thirst));
      expect(find.byKey(ServantNotebookContentKeys.weekStrip), findsOneWidget);
    });

    testWidgets("the water holds the day's core items by their short names", (
      tester,
    ) async {
      await pumpContent(tester);

      final labels = [
        for (int i = 0; i < 3; i++)
          tester
              .widget<Text>(find.byKey(ServantWaterTodayKeys.dropLabelFor(i)))
              .data,
      ];
      expect(labels, [
        for (final item in [prime, bible, compline])
          NotebookItemCatalog.shortLabelFor(t, item.key),
      ]);
      expect(
        tester
            .widget<Text>(find.byKey(ServantWaterTodayKeys.dropSublabelFor(1)))
            .data,
        '١ من ٢',
      );
    });

    testWidgets('a day before today names its water and its tree line by it', (
      tester,
    ) async {
      final nextDay = today.plusDays(1);
      await pumpContent(tester, shownOn: nextDay);

      final dayName = today.nameIn(t, nextDay);
      expect(
        tester.widget<Text>(find.byKey(ServantWaterTodayKeys.title)).data,
        'مية $dayName',
      );
      expect(
        tester.widget<Text>(find.byKey(ServantNotebookHeaderKeys.status)).data,
        contains(dayName),
      );
    });

    testWidgets(
      'a drop toggles done or not, and a counted one counts up to its target '
      'then back to none',
      (tester) async {
        final marks = await pumpContent(
          tester,
          dayView: DayView(
            day: selectedDay,
            editable: true,
            complete: false,
            items: [prime, bible.copyWith(value: 2), compline],
            progress: progress,
          ),
        );

        for (int i = 0; i < 3; i++) {
          await tester.tap(find.byKey(ServantWaterTodayKeys.dropFor(i)));
        }
        await tester.pump();

        expect(marks, [(prime.key, 1), (bible.key, 0), (compline.key, 0)]);
      },
    );

    testWidgets('a counted drop below its target counts one more', (
      tester,
    ) async {
      final marks = await pumpContent(tester);

      await tester.tap(find.byKey(ServantWaterTodayKeys.dropFor(1)));
      await tester.pump();

      expect(marks, [(bible.key, bible.value + 1)]);
    });

    testWidgets('a counter counts its item up and down', (tester) async {
      final marks = await pumpContent(tester);

      await tester.tap(
        counterButton(jesusPrayer.key, ServantRingCounterKeys.incrementButton),
      );
      await tester.tap(
        counterButton(jesusPrayer.key, ServantRingCounterKeys.decrementButton),
      );
      await tester.pump();

      expect(marks, [
        (jesusPrayer.key, jesusPrayer.value + 1),
        (jesusPrayer.key, jesusPrayer.value - 1),
      ]);
    });

    testWidgets('a prayer button ticks the prayer', (tester) async {
      final marks = await pumpContent(tester);

      await tester.tap(
        find.byKey(ServantPrayerButtonsKeys.buttonFor(terce.key)),
      );
      await tester.pump();

      expect(marks, [(terce.key, 1)]);
    });

    testWidgets('a day that can no longer be marked takes no marks', (
      tester,
    ) async {
      final marks = await pumpContent(tester, dayView: dayOf(editable: false));

      await tester.tap(find.byKey(ServantWaterTodayKeys.dropFor(0)));
      await tester.tap(
        counterButton(jesusPrayer.key, ServantRingCounterKeys.incrementButton),
      );
      await tester.tap(
        find.byKey(ServantPrayerButtonsKeys.buttonFor(terce.key)),
      );
      await tester.pump();

      expect(marks, isEmpty);
    });

    testWidgets('a day picked in the week loads', (tester) async {
      final loaded = <String>[];
      await pumpContent(tester, onLoadDay: loaded.add);

      await tester.tap(
        find.byKey(ServantWeekStripKeys.dayFor(weekDays[1].day)),
      );
      await tester.pump();

      expect(loaded, [weekDays[1].day]);
    });

    testWidgets('at phone width the week shows all seven days whole, the '
        'oldest too', (tester) async {
      final sevenDays = [
        for (int daysBack = 6; daysBack >= 0; daysBack--)
          DayRangeItem(
            day: today.plusDays(-daysBack).wire,
            complete: daysBack.isOdd,
            marked: true,
          ),
      ];
      const phoneWidth = 360.0;
      await pumpContent(tester, week: sevenDays, width: phoneWidth);

      final screen = Offset.zero & tester.view.physicalSize;
      expect(
        [
          for (final day in sevenDays)
            if (tester.getRect(find.byKey(ServantWeekStripKeys.dayFor(day.day)))
                case final shown when screen.intersect(shown) != shown)
              day.day,
        ],
        isEmpty,
      );
    });

    testWidgets('communion and confession each record their sacrament', (
      tester,
    ) async {
      final recorded = <SacramentKind>[];
      await pumpContent(tester, onRecordSacrament: recorded.add);

      await tester.tap(find.byKey(ServantSacramentButtonsKeys.communionButton));
      await tester.tap(
        find.byKey(ServantSacramentButtonsKeys.confessionButton),
      );
      await tester.pump();

      expect(recorded, [SacramentKind.communion, SacramentKind.confession]);
    });

    testWidgets('a day before today offers communion but not confession', (
      tester,
    ) async {
      await pumpContent(tester, shownOn: today.plusDays(1));

      expect(
        find.byKey(ServantSacramentButtonsKeys.communionButton),
        findsOneWidget,
      );
      expect(
        find.byKey(ServantSacramentButtonsKeys.confessionButton),
        findsNothing,
      );
    });

    testWidgets(
      'marks waiting for the network are announced as they change',
      (tester) async {
        final handle = tester.ensureSemantics();

        await pumpContent(tester, queuedMarksCount: 2);

        final bannerFinder = find.byKey(
          ServantOfflineQueueBannerKeys.self,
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
  });
}
