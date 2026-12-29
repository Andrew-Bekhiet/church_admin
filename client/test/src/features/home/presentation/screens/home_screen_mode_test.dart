import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_drawer.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_list_header.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_cards.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_chip.dart';
import 'package:church_admin/src/features/meetings/domain/models/service.dart';
import 'package:church_admin/src/features/places/domain/models/area.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';
import '../../../../utils.dart';
import '../../support/home_database_fixture.dart';
import '../../support/home_screen_harness.dart';

void main() {
  late HomeScreenHarness harness;
  final modeChipSlot = find
      .ancestor(of: find.byType(HomeModeChip), matching: find.byType(Align))
      .first;

  setUp(() => harness = HomeScreenHarness());

  tearDown(defaultTearDown);

  group('mode cards', () {
    testWidgets('tapping the church data card lands on the areas tab', (
      tester,
    ) async {
      const areaTotal = 7;
      harness.database = HomeDatabaseFixture(totals: {Area: areaTotal});
      await harness.pump(tester);

      await tester.tap(
        find.byKey(HomeModeCardsKeys.modeKeyFor(HomeMode.churchData)),
      );
      await tester.pumpAndSettle();

      expect(
        tester.textIn(find.byKey(HomeListHeaderKeys.title)),
        '$areaTotal المناطق',
      );
      expect(
        harness.selectedIndexOf(tester),
        harness.indexOfTab(HomeMode.churchData, HomeTab.areas),
      );
      await harness.unmount(tester);
    });

    testWidgets('tapping the active mode card lands on its services tab', (
      tester,
    ) async {
      const serviceTotal = 3;
      harness.database = HomeDatabaseFixture(totals: {Service: serviceTotal});
      await harness.pump(tester);

      await tester.tap(
        find.byKey(HomeModeCardsKeys.modeKeyFor(HomeMode.sundaySchool)),
      );
      await tester.pumpAndSettle();

      expect(
        tester.textIn(find.byKey(HomeListHeaderKeys.title)),
        '$serviceTotal الخدمات',
      );
      expect(
        harness.selectedIndexOf(tester),
        harness.indexOfTab(HomeMode.sundaySchool, HomeTab.services),
      );
      await harness.unmount(tester);
    });

    testWidgets('tapping the sunday school card lands on the services tab', (
      tester,
    ) async {
      const serviceTotal = 3;
      harness.database = HomeDatabaseFixture(totals: {Service: serviceTotal});
      harness.preferences.lastHomeMode = HomeMode.churchData;
      await harness.pump(tester);

      await tester.tap(
        find.byKey(HomeModeCardsKeys.modeKeyFor(HomeMode.sundaySchool)),
      );
      await tester.pumpAndSettle();

      expect(
        tester.textIn(find.byKey(HomeListHeaderKeys.title)),
        '$serviceTotal الخدمات',
      );
      expect(
        harness.selectedIndexOf(tester),
        harness.indexOfTab(HomeMode.sundaySchool, HomeTab.services),
      );
      await harness.unmount(tester);
    });
  });

  group('changing mode from the drawer on the summary', () {
    testWidgets('stays on the summary', (tester) async {
      await harness.pump(tester);

      await harness.openDrawer(tester);
      await tester.tap(find.byKey(HomeDrawerKeys.switchMode));
      await tester.pumpAndSettle();

      expect(find.byType(HomeListHeader), findsNothing);
      expect(
        harness.selectedIndexOf(tester),
        harness.indexOfTab(HomeMode.churchData, HomeTab.summary),
      );
      await harness.unmount(tester);
    });
  });

  group('app bar mode chip', () {
    testWidgets('on a list tab names the current mode', (tester) async {
      await harness.pump(tester);
      await harness.selectTab(tester, HomeTab.services);

      expect(
        tester.textIn(find.byType(HomeModeChip)),
        HomeMode.sundaySchool.label,
      );
      await harness.unmount(tester);
    });

    testWidgets('pressing it switches to the other mode', (tester) async {
      await harness.pump(tester);
      await harness.selectTab(tester, HomeTab.services);

      await tester.tap(find.byType(HomeModeChip));
      await tester.pumpAndSettle();

      expect(
        tester.textIn(find.byType(HomeModeChip)),
        HomeMode.churchData.label,
      );
      await harness.unmount(tester);
    });

    testWidgets('takes no width on the summary', (tester) async {
      await harness.pump(tester);

      expect(tester.getSize(modeChipSlot).width, 0);
      await harness.unmount(tester);
    });

    testWidgets('takes its full width on a list tab', (tester) async {
      await harness.pump(tester);
      await harness.selectTab(tester, HomeTab.services);

      expect(
        tester.getSize(modeChipSlot).width,
        tester.getSize(find.byType(HomeModeChip)).width,
      );
      await harness.unmount(tester);
    });
  });

  group('changing mode from the drawer', () {
    testWidgets('after swiping to the persons tab lands on the persons tab of '
        'the other mode', (tester) async {
      await harness.pump(tester);
      await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();
      await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();

      await harness.openDrawer(tester);
      await tester.tap(find.byKey(HomeDrawerKeys.switchMode));
      await tester.pumpAndSettle();

      expect(
        harness.selectedIndexOf(tester),
        harness.indexOfTab(HomeMode.churchData, HomeTab.churchDataPersons),
      );
      expect(
        tester.textIn(harness.destinationOf(HomeTab.churchDataPersons)),
        'الأفراد',
      );
      await harness.unmount(tester);
    });

    testWidgets('on the persons tab lands on the persons tab of the other '
        'mode', (tester) async {
      await harness.pump(tester);
      await harness.selectTab(tester, HomeTab.sundaySchoolPersons);

      await harness.openDrawer(tester);
      await tester.tap(find.byKey(HomeDrawerKeys.switchMode));
      await tester.pumpAndSettle();

      expect(
        harness.selectedIndexOf(tester),
        harness.indexOfTab(HomeMode.churchData, HomeTab.churchDataPersons),
      );
      expect(
        tester.textIn(harness.destinationOf(HomeTab.churchDataPersons)),
        'الأفراد',
      );
      await harness.unmount(tester);
    });

    testWidgets('on a tab the other mode lacks lands on the second tab', (
      tester,
    ) async {
      harness.preferences.lastHomeMode = HomeMode.churchData;
      await harness.pump(tester);
      await harness.selectTab(tester, HomeTab.streets);

      await harness.openDrawer(tester);
      await tester.tap(find.byKey(HomeDrawerKeys.switchMode));
      await tester.pumpAndSettle();

      expect(
        harness.selectedIndexOf(tester),
        harness.indexOfTab(HomeMode.sundaySchool, HomeTab.services),
      );
      await harness.unmount(tester);
    });
  });
}
