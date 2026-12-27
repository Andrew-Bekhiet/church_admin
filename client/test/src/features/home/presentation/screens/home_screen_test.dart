import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/domain/models/home_mode.dart';
import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_list_header.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_cards.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_mode_chip.dart';
import 'package:church_admin/src/features/home/presentation/widgets/home_search_bar.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../shown_texts.dart';
import '../../../../utils.dart';
import '../../support/home_database_fixture.dart';
import '../../support/home_screen_harness.dart';
import '../../support/recording_user_persistence_service.dart';

void main() {
  late HomeScreenHarness harness;

  setUp(() => harness = HomeScreenHarness());

  tearDown(defaultTearDown);

  group('home cubit lifetime', () {
    testWidgets(
      'unmounting the home screen leaves the shared home cubit open',
      (
        tester,
      ) async {
        await harness.pump(tester, settle: false);
        await tester.pumpWidget(const SizedBox.shrink());

        expect(HomeCubit.I.isClosed, isFalse);
        await harness.unmount(tester);
      },
    );

    testWidgets('disposing the providers after the home screen is unmounted '
        'closes the home cubit cleanly', (tester) async {
      await harness.pump(tester, settle: false);
      await tester.pumpWidget(const SizedBox.shrink());

      final homeCubit = HomeCubit.I;
      resetGlobalProviderContainer();
      await harness.finishAsyncDisposal(tester);

      expect(homeCubit.isClosed, isTrue);
    });
  });

  group('app lifecycle', () {
    testWidgets('resuming the app while unlocked records the user as active', (
      tester,
    ) async {
      await harness.pump(tester);

      harness
        ..moveAppToBackground(tester)
        ..returnAppToInactive(tester);
      harness.persistence.records.clear();
      harness.resumeApp(tester);

      expect(harness.persistence.records, [UserPresenceRecord.active]);
      await harness.unmount(tester);
    });

    testWidgets('resuming the app while locked records last seen', (
      tester,
    ) async {
      harness.isLocked = true;
      await harness.pump(tester);

      harness
        ..moveAppToBackground(tester)
        ..returnAppToInactive(tester);
      harness.persistence.records.clear();
      harness.resumeApp(tester);

      expect(harness.persistence.records, [UserPresenceRecord.lastSeen]);
      await harness.unmount(tester);
    });

    testWidgets('pausing the app records last seen', (tester) async {
      await harness.pump(tester);

      harness.moveAppToBackground(tester);

      expect(harness.persistence.records.last, UserPresenceRecord.lastSeen);
      await harness.unmount(tester);
    });
  });

  group('navigation bar', () {
    testWidgets('has a destination for every tab of the mode', (tester) async {
      await harness.pump(tester);

      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.destinations, hasLength(HomeMode.sundaySchool.tabs.length));
      await harness.unmount(tester);
    });

    testWidgets('starts on the summary', (tester) async {
      await harness.pump(tester);

      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 0);
      await harness.unmount(tester);
    });

    testWidgets('tapping a destination moves to that tab', (tester) async {
      await harness.pump(tester);
      final tabs = HomeMode.sundaySchool.tabs;
      final target = tabs.last;

      await harness.selectTab(tester, target);

      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, tabs.indexOf(target));
      await harness.unmount(tester);
    });
  });

  group('app bar search', () {
    testWidgets('on a list tab offers the search bar', (tester) async {
      await harness.pump(tester);

      await harness.selectTab(tester, HomeTab.services);

      expect(find.byType(HomeSearchBar), findsOneWidget);
      await harness.unmount(tester);
    });

    testWidgets('on the summary offers the search bar', (tester) async {
      await harness.pump(tester);

      expect(find.byType(HomeSearchBar), findsOneWidget);
      await harness.unmount(tester);
    });
  });

  group('list type toggle', () {
    testWidgets('on the services tab switches the grid to a list', (
      tester,
    ) async {
      await harness.pump(tester);
      await harness.selectTab(tester, HomeTab.services);

      await tester.tap(find.byKey(HomeListHeaderKeys.listIcon));
      await tester.pumpAndSettle();

      final button = tester.widget<SegmentedButton<ViewableObjectListType>>(
        find.byType(SegmentedButton<ViewableObjectListType>),
      );
      expect(button.selected, {ViewableObjectListType.list});
      await harness.unmount(tester);
    });

    testWidgets('is absent on a tab with a single list type', (tester) async {
      harness.preferences.lastHomeMode = HomeMode.churchData;
      await harness.pump(tester);

      await harness.selectTab(tester, HomeTab.areas);

      expect(
        find.byType(SegmentedButton<ViewableObjectListType>),
        findsNothing,
      );
      await harness.unmount(tester);
    });
  });

  group('swiping', () {
    testWidgets('moves to the next tab and shows its label', (tester) async {
      await harness.pump(tester);

      await tester.fling(find.byType(PageView), const Offset(400, 0), 1000);
      await tester.pumpAndSettle();

      expect(
        harness.selectedIndexOf(tester),
        harness.indexOfTab(HomeMode.sundaySchool, HomeTab.services),
      );
      expect(
        tester.textIn(harness.destinationOf(HomeTab.services)),
        'الخدمات',
      );

      await harness.unmount(tester);
    });
  });

  group('tab total', () {
    const totals = {Area: 7, Service: 3};

    testWidgets('a church data list tab shows its total and label', (
      tester,
    ) async {
      harness.database = HomeDatabaseFixture(totals: totals);
      harness.preferences.lastHomeMode = HomeMode.churchData;
      await harness.pump(tester);

      await tester.tap(harness.destinationOf(HomeTab.areas));
      await tester.pumpAndSettle();

      expect(
        tester.textIn(find.byKey(HomeListHeaderKeys.title)),
        '${totals[Area]} المناطق',
      );
      await harness.unmount(tester);
    });

    testWidgets('the services tab shows its total and label', (tester) async {
      harness.database = HomeDatabaseFixture(totals: totals);
      await harness.pump(tester);

      await harness.selectTab(tester, HomeTab.services);

      expect(
        tester.textIn(find.byKey(HomeListHeaderKeys.title)),
        '${totals[Service]} الخدمات',
      );
      await harness.unmount(tester);
    });
  });

  group('create button', () {
    testWidgets('on the areas tab opens the new area screen', (tester) async {
      harness.preferences.lastHomeMode = HomeMode.churchData;
      await harness.pump(tester);
      await harness.selectTab(tester, HomeTab.areas);

      await tester.tap(find.byType(FloatingActionButton).first);
      await tester.pumpAndSettle();

      expect(harness.currentLocation, const EditAreaRoute().path);
      await harness.unmount(tester);
    });

    testWidgets('is labelled with what the current tab creates', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      harness.preferences.lastHomeMode = HomeMode.churchData;
      await harness.pump(tester);
      await harness.selectTab(tester, HomeTab.areas);

      expect(
        tester.getSemantics(find.byType(FloatingActionButton).first),
        isSemantics(
          isButton: true,
          hasTapAction: true,
          tooltip: HomeTab.areas.createLabel,
        ),
      );
      handle.dispose();
      await harness.unmount(tester);
    });

    testWidgets('is absent on the summary', (tester) async {
      await harness.pump(tester);

      expect(find.byType(FloatingActionButton), findsNothing);
      await harness.unmount(tester);
    });
  });
}
