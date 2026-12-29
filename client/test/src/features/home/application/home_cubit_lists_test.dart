import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/filter.dart';
import 'package:church_admin/src/features/advanced_search/domain/models/operators/multi_select_operator.dart';
import 'package:church_admin/src/features/data_entry/domain/models/area.dart';
import 'package:church_admin/src/features/data_entry/domain/models/person.dart';
import 'package:church_admin/src/features/data_entry/domain/models/service.dart';
import 'package:church_admin/src/features/data_entry/presentation/widgets/viewable_object_list.dart';
import 'package:church_admin/src/features/home/application/home_cubit.dart';
import 'package:church_admin/src/features/home/application/home_state.dart';
import 'package:church_admin/src/features/home/domain/models/home_mode.dart';
import 'package:church_admin/src/features/home/domain/models/home_tab.dart';
import 'package:church_admin/src/features/user_management/data/models/admin_on_data.dart';
import 'package:church_admin/src/features/user_management/data/models/permissions_set.dart';
import 'package:church_admin/src/features/user_management/data/models/user.dart';
import 'package:church_admin/src/features/user_management/data/models/user_permission.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../utils.dart';
import '../support/home_cubit_fixture.dart';
import '../support/home_database_fixture.dart';

void main() {
  late HomeCubitFixture fixture;

  setUp(() => fixture = HomeCubitFixture());

  tearDown(defaultTearDown);

  group('list type', () {
    blocTest<HomeCubit, HomeState>(
      'a list type chosen on the services tab is kept after switching mode '
      'away and back',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit
          ..selectTab(1)
          ..toggleListType();
        await cubit.switchMode(HomeModeSwitchEntry.drawer);
        await cubit.switchMode(HomeModeSwitchEntry.drawer);
      },
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state.listTypeOf(HomeTab.services),
        ViewableObjectListType.list,
      ),
    );

    blocTest<HomeCubit, HomeState>(
      'toggling twice on the services tab returns to the grid',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit
        ..selectTab(1)
        ..toggleListType()
        ..toggleListType(),
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state.listTypeOf(HomeTab.services),
        ViewableObjectListType.grid,
      ),
    );

    blocTest<HomeCubit, HomeState>(
      'a tab without a list type stays without one when toggled',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit
        ..selectTab(2)
        ..toggleListType(),
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state.listTypeOf(HomeTab.sundaySchoolPersons),
        isNull,
      ),
    );

    blocTest<HomeCubit, HomeState>(
      'toggling on the summary leaves the services tab as a grid',
      build: () => fixture.buildCubit(),
      act: (cubit) => cubit.toggleListType(),
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state.listTypeOf(HomeTab.services),
        ViewableObjectListType.grid,
      ),
    );
  });

  group('list controllers', () {
    final controllers = <Object?>[];

    setUp(controllers.clear);

    blocTest<HomeCubit, HomeState>(
      'the persons tab uses the same list controller in both modes',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        controllers.add(cubit.listControllerFor(cubit.state.tabs.last));
        await cubit.changeMode(HomeMode.churchData, HomeModeSwitchEntry.drawer);
        controllers.add(cubit.listControllerFor(cubit.state.tabs.last));
      },
      verify: (_) {
        expect(controllers.first, isNotNull);
        expect(controllers.first, same(controllers.last));
      },
    );

    const area = Area(id: 'scoped-area', name: 'Scoped Area');
    blocTest<HomeCubit, HomeState>(
      'a user scoped to an area gets an areas list limited to that area',
      setUp: () => fixture = HomeCubitFixture(
        lastHomeMode: HomeMode.churchData,
        userDataStream: Stream.value(
          const User(
            uid: 'scoped',
            name: 'scoped',
            adminOn: [AdminOnData(permissionId: 'permission', area: area)],
          ),
        ),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(1);
        await pumpEventQueue();
      },
      verify: (_) => expect(fixture.database.latestFiltersByEntity[Area], [
        Filter<Object>(AreaFields().id, MultiSelectOperator.anyOf, [area.id]),
      ]),
    );

    blocTest<HomeCubit, HomeState>(
      'a user with global read access gets an unfiltered areas list',
      setUp: () => fixture = HomeCubitFixture(
        lastHomeMode: HomeMode.churchData,
        userDataStream: Stream.value(
          const User(
            uid: 'global',
            name: 'global',
            permissions: PermissionsSet.fromSet({UserPermission.readAllData}),
          ),
        ),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(1);
        await pumpEventQueue();
      },
      verify: (_) =>
          expect(fixture.database.latestFiltersByEntity[Area], isEmpty),
    );

    blocTest<HomeCubit, HomeState>(
      'closing the cubit disposes the list controllers it created',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(1);
        await cubit.close();
      },
      verify: (_) =>
          expect(fixture.database.disposedEntities, contains(Service)),
    );
  });

  group('tab total', () {
    const totals = {Service: 3, Person: 9};

    blocTest<HomeCubit, HomeState>(
      'follows the total of the selected tab',
      setUp: () => fixture = HomeCubitFixture(
        database: HomeDatabaseFixture(totals: totals),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(1);
        await pumpEventQueue();
        cubit.selectTab(2);
      },
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.currentTabTotal, totals[Person]),
    );

    blocTest<HomeCubit, HomeState>(
      'is absent on the summary',
      setUp: () => fixture = HomeCubitFixture(
        database: HomeDatabaseFixture(totals: totals),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(1);
        await pumpEventQueue();
        cubit.selectTab(0);
      },
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.currentTabTotal, isNull),
    );

    blocTest<HomeCubit, HomeState>(
      'follows the total of the tab a mode change lands on',
      setUp: () => fixture = HomeCubitFixture(
        database: HomeDatabaseFixture(totals: totals),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        cubit.selectTab(2);
        await pumpEventQueue();
        await cubit.changeMode(HomeMode.churchData, HomeModeSwitchEntry.drawer);
      },
      wait: Duration.zero,
      verify: (cubit) => expect(cubit.state.currentTabTotal, totals[Person]),
    );
  });
}
