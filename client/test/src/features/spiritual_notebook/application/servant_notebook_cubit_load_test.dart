import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/spiritual_notebook_bootstrap_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_profile_role.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_range_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const day = ServantNotebookCubitFixture.day;
  const profile = ServantNotebookCubitFixture.profile;
  const prime = ServantNotebookCubitFixture.prime;
  const serverError = ServantNotebookCubitFixture.serverError;
  final initialDay = ServantNotebookCubitFixture.initialDay;
  const week = [
    DayRangeItem(day: '2026-11-25', complete: true, marked: true),
    DayRangeItem(day: day, complete: false, marked: false),
  ];

  late ServantNotebookCubitFixture fixture;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    fixture = ServantNotebookCubitFixture()..stubLoading();
  });

  tearDown(() => fixture.dispose());

  group('ServantNotebookCubit loading', () {
    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'loads today in Cairo for the bootstrap profile',
      build: () => fixture.buildCubit(),
      act: (_) => pumpEventQueue(),
      verify: (cubit) => expect(
        cubit.state,
        ServantNotebookLoaded(
          selectedDay: day,
          dayView: initialDay,
          weekDays: const [],
          today: ServantNotebookCubitFixture.today,
        ),
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'the week strip shows the six days before today in Cairo, and today',
      setUp: () => when(
        () => fixture.notebookApi.getDayRange(
          profile.id,
          from: '2026-11-25',
          to: day,
        ),
      ).thenAnswer((_) async => week),
      build: () => fixture.buildCubit(),
      act: (_) => pumpEventQueue(),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantNotebookLoaded>().having((s) => s.weekDays, 'week', week),
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a profile with the notebook off loads nothing',
      setUp: () => whenListen(
        fixture.bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: CoreProfile(
            id: 'profile-1',
            displayName: 'مينا',
            role: CoreProfileRole.self,
            features: {},
            pinProtected: false,
          ),
        ),
      ),
      build: () => fixture.buildCubit(),
      expect: () => const <ServantNotebookState>[],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'loading sends the marks kept offline before it asks for the day',
      setUp: () => fixture.offlineQueue.enqueue(
        fixture.queuedMark(opId: 'op-old', value: 1),
      ),
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (_) async {
        verifyInOrder([
          () => fixture.notebookApi.sendQueuedMark(
            fixture.queuedMark(opId: 'op-old', value: 1),
          ),
          () => fixture.notebookApi.getDay(profile.id, day),
        ]);
        expect(await fixture.offlineQueue.readAll(), isEmpty);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'marks kept offline go out when the network comes back',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        fixture.connectivity.add(false);
        await pumpEventQueue();
        await fixture.offlineQueue.enqueue(
          fixture.queuedMark(opId: 'op-old', value: 1),
        );
        fixture.connectivity.add(true);
        await pumpEventQueue();
      },
      verify: (cubit) async {
        verify(
          () => fixture.notebookApi.sendQueuedMark(
            fixture.queuedMark(opId: 'op-old', value: 1),
          ),
        ).called(1);
        expect(await fixture.offlineQueue.readAll(), isEmpty);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a day that failed to load is loaded again once the network comes back',
      setUp: () => when(
        () => fixture.notebookApi.getDay(profile.id, day),
      ).thenThrow(serverError),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        when(
          () => fixture.notebookApi.getDay(profile.id, day),
        ).thenAnswer((_) async => initialDay);
        fixture.connectivity
          ..add(false)
          ..add(true);
        await pumpEventQueue();
      },
      expect: () => [
        const ServantNotebookLoading(selectedDay: day),
        const ServantNotebookLoadFailed(selectedDay: day, error: serverError),
        const ServantNotebookLoading(selectedDay: day),
        isA<ServantNotebookLoaded>().having(
          (loaded) => loaded.dayView,
          'dayView',
          initialDay,
        ),
      ],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a day picked while another is loading wins over the older answer',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        const olderDay = '2026-11-30';
        final slowDay = Completer<DayView>();
        when(
          () => fixture.notebookApi.getDay(profile.id, olderDay),
        ).thenAnswer((_) => slowDay.future);
        await pumpEventQueue();
        final older = cubit.sendQueuedMarksThenLoadDay(olderDay);
        await pumpEventQueue();
        await cubit.sendQueuedMarksThenLoadDay(day);
        slowDay.complete(
          DayView(
            day: olderDay,
            editable: true,
            complete: false,
            items: const [prime],
            progress: ServantNotebookCubitFixture.progress,
          ),
        );
        await older;
      },
      verify: (cubit) => expect(
        (cubit.state as ServantNotebookLoaded).dayView,
        initialDay,
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a notebook turned off while open hides itself',
      setUp: () => when(
        () => fixture.notebookApi.getDay(profile.id, day),
      ).thenThrow(const CoreFeatureDisabledException(message: 'Off')),
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) =>
          expect(cubit.state, isA<ServantNotebookFeatureDisabled>()),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a first load that fails says why',
      setUp: () => when(
        () => fixture.notebookApi.getDay(profile.id, day),
      ).thenThrow(serverError),
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state,
        const ServantNotebookLoadFailed(selectedDay: day, error: serverError),
      ),
    );
  });

  group('ServantNotebookCubit «بيتا»', () {
    for (final isBeta in [true, false]) {
      blocTest<ServantNotebookCubit, ServantNotebookState>(
        'follows spiritual_notebook_beta when it is $isBeta',
        setUp: () {
          fixture.isBeta = isBeta;
        },
        build: () => fixture.buildCubit(),
        verify: (cubit) => expect(cubit.isBeta, isBeta),
      );
    }
  });
}
