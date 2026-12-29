import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/tree_watering.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_item_type.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const day = ServantNotebookCubitFixture.day;
  const profile = ServantNotebookCubitFixture.profile;
  const prime = ServantNotebookCubitFixture.prime;
  final progress = ServantNotebookCubitFixture.progress;
  final initialDay = ServantNotebookCubitFixture.initialDay;
  final serverDay = ServantNotebookCubitFixture.serverDay;

  late ServantNotebookCubitFixture fixture;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    fixture = ServantNotebookCubitFixture()..stubLoading();
  });

  tearDown(() => fixture.dispose());

  DayView dayWith(DayItem item) => DayView(
    day: day,
    editable: true,
    complete: false,
    items: [item],
    progress: progress,
  );

  TreeWatering? wateringOf(ServantNotebookState state) => switch (state) {
    ServantNotebookLoaded(:final watering) => watering,
    _ => null,
  };

  group('ServantNotebookCubit watering the tree', () {
    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark the Core takes that fills a drop of the water waters it',
      setUp: () => fixture.stubMark(value: 1, answer: () async => serverDay),
      build: () => fixture.buildCubit(),
      act: (cubit) => fixture.mark(cubit, 1),
      verify: (cubit) => expect(
        wateringOf(cubit.state),
        isA<TreeWatering>().having((w) => w.itemKey, 'itemKey', prime.key),
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a counted drop waters the tree only once it reaches its target',
      setUp: () {
        const bible = DayItem(
          key: 'bible',
          type: CoreItemType.count,
          target: 2,
          value: 0,
          core: true,
        );
        when(
          () => fixture.notebookApi.getDay(profile.id, day),
        ).thenAnswer((_) async => dayWith(bible));
        for (final value in [1, 2]) {
          fixture.stubMark(
            itemKey: bible.key,
            value: value,
            answer: () async => dayWith(bible.copyWith(value: value)),
          );
        }
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await fixture.mark(cubit, 1, itemKey: 'bible');
        expect(wateringOf(cubit.state), isNull);
        await fixture.mark(cubit, 2, itemKey: 'bible');
      },
      verify: (cubit) => expect(wateringOf(cubit.state), isNotNull),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark outside the water leaves the tree as it is',
      setUp: () {
        const terce = DayItem(
          key: 'prayer_terce',
          type: CoreItemType.check,
          target: 1,
          value: 0,
          core: false,
        );
        when(
          () => fixture.notebookApi.getDay(profile.id, day),
        ).thenAnswer((_) async => dayWith(terce));
        fixture.stubMark(
          itemKey: terce.key,
          value: 1,
          answer: () async => dayWith(terce.copyWith(value: 1)),
        );
      },
      build: () => fixture.buildCubit(),
      act: (cubit) => fixture.mark(cubit, 1, itemKey: 'prayer_terce'),
      verify: (cubit) => expect(wateringOf(cubit.state), isNull),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'emptying a drop leaves the tree as it is',
      setUp: () {
        when(
          () => fixture.notebookApi.getDay(profile.id, day),
        ).thenAnswer((_) async => serverDay);
        fixture.stubMark(value: 0, answer: () async => initialDay);
      },
      build: () => fixture.buildCubit(),
      act: (cubit) => fixture.mark(cubit, 0),
      verify: (cubit) => expect(wateringOf(cubit.state), isNull),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark kept offline waters nothing until the Core takes it',
      setUp: () => fixture.stubMark(
        value: 1,
        answer: () =>
            Future.error(const CoreNetworkException(message: 'Offline')),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) => fixture.mark(cubit, 1),
      verify: (cubit) => expect(wateringOf(cubit.state), isNull),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'filling the same drop again waters the tree again',
      setUp: () => fixture
        ..stubMark(value: 1, answer: () async => serverDay)
        ..stubMark(value: 0, answer: () async => initialDay),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await fixture.mark(cubit, 1);
        final first = wateringOf(cubit.state);
        await fixture.mark(cubit, 0);
        await fixture.mark(cubit, 1);

        expect(wateringOf(cubit.state), isNot(same(first)));
      },
    );
  });
}
