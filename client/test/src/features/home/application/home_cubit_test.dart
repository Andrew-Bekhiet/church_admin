import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/entity_kit/domain/models/viewable_object_list_type.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
import 'package:church_admin/src/features/user_management/domain/models/home_mode.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../utils.dart';
import '../support/home_cubit_fixture.dart';

void main() {
  late HomeCubitFixture fixture;

  setUp(() => fixture = HomeCubitFixture());

  tearDown(defaultTearDown);

  group('initial mode', () {
    blocTest<HomeCubit, HomeState>(
      'starts in the mode the user used last',
      setUp: () =>
          fixture = HomeCubitFixture(lastHomeMode: HomeMode.churchData),
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.mode, HomeMode.churchData),
    );

    blocTest<HomeCubit, HomeState>(
      'starts in sunday school when no mode was stored',
      setUp: () => fixture = HomeCubitFixture(lastHomeMode: null),
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.mode, HomeMode.sundaySchool),
    );
  });

  group('tabs', () {
    blocTest<HomeCubit, HomeState>(
      'the services tab starts as a grid',
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state.listTypeOf(HomeTab.services),
        ViewableObjectListType.grid,
      ),
    );

    blocTest<HomeCubit, HomeState>(
      'the services tab is a grid after switching from church data mode',
      setUp: () =>
          fixture = HomeCubitFixture(lastHomeMode: HomeMode.churchData),
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.switchMode(HomeModeSwitchEntry.drawer),
      verify: (cubit) => expect(
        cubit.state.listTypeOf(HomeTab.services),
        ViewableObjectListType.grid,
      ),
    );

    blocTest<HomeCubit, HomeState>(
      'switching mode is tracked with where it was switched from',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.switchMode(HomeModeSwitchEntry.appBarChip),
      verify: (_) => expect(
        fixture.analytics.trackedEvents.single,
        isA<HomeModeSwitch>()
            .having((event) => event.from, 'from', HomeMode.sundaySchool)
            .having((event) => event.to, 'to', HomeMode.churchData)
            .having(
              (event) => event.entry,
              'entry',
              HomeModeSwitchEntry.appBarChip,
            ),
      ),
    );

    blocTest<HomeCubit, HomeState>(
      'selecting a tab past the last one lands on the last tab',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.selectTab(cubit.state.tabs.length),
      wait: Duration.zero,
      verify: (cubit) =>
          expect(cubit.state.currentTabIndex, cubit.state.tabs.length - 1),
    );

    blocTest<HomeCubit, HomeState>(
      'selecting a tab before the first one lands on the summary',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit
        ..selectTab(2)
        ..selectTab(-1),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.currentTab, HomeTab.summary),
    );
  });

  group('changing mode', () {
    blocTest<HomeCubit, HomeState>(
      'from the sunday school persons tab lands on the church data persons tab',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(2);
        await cubit.changeMode(HomeMode.churchData, HomeModeSwitchEntry.drawer);
      },
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state.mode, HomeMode.churchData);
        expect(cubit.state.currentTab.entity, Person);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'from the church data persons tab lands on the sunday school persons tab',
      setUp: () =>
          fixture = HomeCubitFixture(lastHomeMode: HomeMode.churchData),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(5);
        await cubit.changeMode(
          HomeMode.sundaySchool,
          HomeModeSwitchEntry.drawer,
        );
      },
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state.mode, HomeMode.sundaySchool);
        expect(cubit.state.currentTab.entity, Person);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'from a tab the other mode lacks lands on the second tab',
      setUp: () =>
          fixture = HomeCubitFixture(lastHomeMode: HomeMode.churchData),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(3);
        await cubit.changeMode(
          HomeMode.sundaySchool,
          HomeModeSwitchEntry.drawer,
        );
      },
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.currentTabIndex, 1),
    );

    blocTest<HomeCubit, HomeState>(
      'from the services tab lands on the second tab of church data',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(1);
        await cubit.changeMode(HomeMode.churchData, HomeModeSwitchEntry.drawer);
      },
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.currentTabIndex, 1),
    );

    blocTest<HomeCubit, HomeState>(
      'from the summary stays on the summary',
      build: () => fixture.buildCubit(),
      act: (cubit) =>
          cubit.changeMode(HomeMode.churchData, HomeModeSwitchEntry.drawer),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.currentTabIndex, 0),
    );

    blocTest<HomeCubit, HomeState>(
      'switching mode moves from sunday school to church data',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.switchMode(HomeModeSwitchEntry.drawer),
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.mode, HomeMode.churchData),
    );

    blocTest<HomeCubit, HomeState>(
      'switching mode twice returns to sunday school',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await cubit.switchMode(HomeModeSwitchEntry.drawer);
        await cubit.switchMode(HomeModeSwitchEntry.drawer);
      },
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.mode, HomeMode.sundaySchool),
    );

    blocTest<HomeCubit, HomeState>(
      'remembers the new mode for the next start',
      build: () => fixture.buildCubit(),
      act: (cubit) =>
          cubit.changeMode(HomeMode.churchData, HomeModeSwitchEntry.drawer),
      wait: Duration.zero,
      verify: (_) =>
          expect(fixture.preferences.lastHomeMode, HomeMode.churchData),
    );
  });

  group('opening the first tab of a mode', () {
    blocTest<HomeCubit, HomeState>(
      'from the summary lands on the first list tab of church data',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.openFirstTabOf(HomeMode.churchData),
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state.mode, HomeMode.churchData);
        expect(cubit.state.currentTab, HomeTab.areas);
        expect(fixture.preferences.lastHomeMode, HomeMode.churchData);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'of the mode already active lands on its first list tab',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.openFirstTabOf(HomeMode.sundaySchool),
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state.mode, HomeMode.sundaySchool);
        expect(cubit.state.currentTab, HomeTab.services);
      },
    );

    blocTest<HomeCubit, HomeState>(
      'of the mode already active is not tracked as a mode switch',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.openFirstTabOf(cubit.state.mode),
      wait: Duration.zero,
      verify: (_) => expect(
        fixture.analytics.trackedEvents.whereType<HomeModeSwitch>(),
        isEmpty,
      ),
    );
  });
}
