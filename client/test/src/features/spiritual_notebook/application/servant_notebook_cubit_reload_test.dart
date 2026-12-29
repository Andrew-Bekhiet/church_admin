import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const day = ServantNotebookCubitFixture.day;
  const profile = ServantNotebookCubitFixture.profile;
  const serverError = ServantNotebookCubitFixture.serverError;
  final fixedNow = ServantNotebookCubitFixture.fixedNow;
  final initialDay = ServantNotebookCubitFixture.initialDay;
  final serverDay = ServantNotebookCubitFixture.serverDay;
  const yesterday = '2026-11-30';

  late ServantNotebookCubitFixture fixture;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    fixture = ServantNotebookCubitFixture()..stubLoading();
  });

  tearDown(() => fixture.dispose());

  group('ServantNotebookCubit reloading', () {
    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'refreshing after a first load that failed loads the day again',
      setUp: () => when(
        () => fixture.notebookApi.getDay(profile.id, day),
      ).thenThrow(serverError),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        when(
          () => fixture.notebookApi.getDay(profile.id, day),
        ).thenAnswer((_) async => initialDay);
        await withClock(Clock.fixed(fixedNow), cubit.refresh);
      },
      skip: 1,
      expect: () => [
        const ServantNotebookLoadFailed(selectedDay: day, error: serverError),
        const ServantNotebookLoading(selectedDay: day),
        isA<ServantNotebookLoaded>().having(
          (s) => s.dayView,
          'day',
          initialDay,
        ),
      ],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'refreshing keeps the shown day until the Core sends it again',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        when(
          () => fixture.notebookApi.getDay(profile.id, day),
        ).thenAnswer((_) async => serverDay);
        await withClock(Clock.fixed(fixedNow), cubit.refresh);
      },
      skip: 2,
      expect: () => [
        isA<ServantNotebookReloading>().having(
          (s) => s.dayView,
          'day',
          initialDay,
        ),
        isA<ServantNotebookLoaded>().having((s) => s.dayView, 'day', serverDay),
      ],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a reload that finds queued marks the Core refuses for good tells the '
      'servant how many',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        await fixture.offlineQueue.enqueue(
          fixture.queuedMark(opId: 'op-old', value: 1),
        );
        when(
          () => fixture.notebookApi.sendQueuedMark(any()),
        ).thenThrow(const CoreConflictException(message: 'Day closed'));
        await withClock(
          Clock.fixed(fixedNow),
          () => cubit.sendQueuedMarksThenLoadDay(day),
        );
      },
      skip: 2,
      expect: () => [
        isA<ServantNotebookReloading>(),
        isA<ServantNotebookNotified>().having(
          (s) => s.notice,
          'notice',
          isA<QueuedMarksRefused>().having((n) => n.count, 'count', 1),
        ),
      ],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a day that fails to load leaves the shown day picked and says why',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        when(
          () => fixture.notebookApi.getDay(profile.id, yesterday),
        ).thenThrow(serverError);
        await withClock(
          Clock.fixed(fixedNow),
          () => cubit.sendQueuedMarksThenLoadDay(yesterday),
        );
      },
      skip: 2,
      expect: () => [
        isA<ServantNotebookReloading>()
            .having((s) => s.selectedDay, 'selectedDay', yesterday)
            .having((s) => s.dayView, 'day', initialDay),
        isA<ServantNotebookNotified>()
            .having((s) => s.selectedDay, 'selectedDay', day)
            .having((s) => s.dayView, 'day', initialDay)
            .having(
              (s) => s.notice,
              'notice',
              isA<ServantActionFailed>().having(
                (n) => n.error,
                'error',
                serverError,
              ),
            ),
      ],
    );
  });
}
