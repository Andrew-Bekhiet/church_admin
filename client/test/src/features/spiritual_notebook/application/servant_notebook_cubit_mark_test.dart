import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const day = ServantNotebookCubitFixture.day;
  const profile = ServantNotebookCubitFixture.profile;
  const prime = ServantNotebookCubitFixture.prime;
  final fixedNow = ServantNotebookCubitFixture.fixedNow;
  final initialDay = ServantNotebookCubitFixture.initialDay;
  final tickedDay = ServantNotebookCubitFixture.tickedDay;
  final serverDay = ServantNotebookCubitFixture.serverDay;

  late ServantNotebookCubitFixture fixture;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    fixture = ServantNotebookCubitFixture()..stubLoading();
  });

  tearDown(() => fixture.dispose());

  group('ServantNotebookCubit marking', () {
    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'marking an item shows it at once, then the Core answer',
      setUp: () => fixture.stubMark(value: 1, answer: () async => serverDay),
      build: () => fixture.buildCubit(),
      act: (cubit) => fixture.mark(cubit, 1),
      skip: 2,
      expect: () => [
        ServantNotebookLoaded(
          selectedDay: day,
          dayView: tickedDay,
          weekDays: const [],
          today: ServantNotebookCubitFixture.today,
        ),
        isA<ServantNotebookLoaded>().having(
          (s) => s.dayView,
          'day',
          serverDay,
        ),
      ],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'two quick taps on one item leave the Core with the latest one',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        // The Core sets the value each request carries when it arrives.
        int? coreValue;
        final slowNetwork = Completer<void>();
        fixture
          ..stubMark(
            value: 1,
            answer: () async {
              await slowNetwork.future;
              coreValue = 1;

              return tickedDay;
            },
          )
          ..stubMark(
            value: 0,
            answer: () async {
              coreValue = 0;

              return initialDay;
            },
          );
        await pumpEventQueue();
        final first = withClock(
          Clock.fixed(fixedNow),
          () => cubit.markItem(itemKey: prime.key, value: 1),
        );
        final second = withClock(
          Clock.fixed(fixedNow),
          () => cubit.markItem(itemKey: prime.key, value: 0),
        );
        await pumpEventQueue();
        slowNetwork.complete();
        await (first, second).wait;

        expect(coreValue, 0);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark that reaches a streak milestone celebrates it',
      setUp: () => fixture.stubMark(
        value: 1,
        answer: () async => DayView.fromJson(const {
          'day': day,
          'editable': true,
          'progress': {'streak': 15, 'streak_milestone': 15},
        }),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) => fixture.mark(cubit, 1),
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantNotebookNotified>().having(
          (s) => s.notice,
          'notice',
          isA<StreakMilestoneReached>().having((n) => n.days, 'days', 15),
        ),
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark refused by the Core puts the day back and says why, every time',
      setUp: () => fixture.stubMark(
        value: 1,
        answer: () => Future.error(const CoreForbiddenException(message: 'No')),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await fixture.mark(cubit, 1);
        await fixture.mark(cubit, 1);
      },
      skip: 2,
      expect: () => [
        for (int i = 0; i < 2; i++) ...[
          isA<ServantNotebookLoaded>().having(
            (s) => s.dayView,
            'day',
            tickedDay,
          ),
          isA<ServantNotebookNotified>()
              .having((s) => s.dayView, 'day', initialDay)
              .having((s) => s.notice, 'notice', isA<ServantActionFailed>()),
        ],
      ],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'with no network the mark is queued with the op_id it was sent with',
      setUp: () => fixture.stubMark(
        value: 1,
        answer: () =>
            Future.error(const CoreNetworkException(message: 'Offline')),
      ),
      build: () => fixture.buildCubit(),
      act: (cubit) => fixture.mark(cubit, 1),
      verify: (cubit) async {
        final sentOpId =
            verify(
                  () => fixture.notebookApi.markItem(
                    profileId: profile.id,
                    day: day,
                    opId: captureAny(named: 'opId'),
                    item: prime.key,
                    value: 1,
                  ),
                ).captured.single
                as String;
        final queued = await fixture.offlineQueue.readAll();
        expect(queued.single.opId, sentOpId);
        expect(queued.single.value, 1);
        expect((cubit.state as ServantNotebookLoaded).queuedMarksCount, 1);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'an older tap that loses its network after a newer tap on the same item '
      'is not queued',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        final olderTap = Completer<DayView>();
        fixture
          ..stubMark(value: 1, answer: () => olderTap.future)
          ..stubMark(value: 0, answer: () async => initialDay);
        await pumpEventQueue();
        final older = withClock(
          Clock.fixed(fixedNow),
          () => cubit.markItem(itemKey: prime.key, value: 1),
        );
        final newer = withClock(
          Clock.fixed(fixedNow),
          () => cubit.markItem(itemKey: prime.key, value: 0),
        );
        await pumpEventQueue();
        olderTap.completeError(const CoreNetworkException(message: 'Offline'));
        await (older, newer).wait;
      },
      verify: (_) async =>
          expect(await fixture.offlineQueue.readAll(), isEmpty),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'while marks wait offline, a newer mark for the same item replaces the '
      'queued one, so the older value never reaches the Core',
      setUp: () {
        when(
          () => fixture.notebookApi.sendQueuedMark(any()),
        ).thenThrow(const CoreNetworkException(message: 'Offline'));
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        await fixture.offlineQueue.enqueue(
          fixture.queuedMark(opId: 'op-offline', value: 1),
        );
        when(
          () => fixture.notebookApi.sendQueuedMark(any()),
        ).thenAnswer((_) async => initialDay);
        await fixture.mark(cubit, 0);
      },
      verify: (_) async {
        verifyNever(
          () => fixture.notebookApi.sendQueuedMark(
            fixture.queuedMark(opId: 'op-offline', value: 1),
          ),
        );
        verifyNever(
          () => fixture.notebookApi.markItem(
            profileId: any(named: 'profileId'),
            day: any(named: 'day'),
            opId: any(named: 'opId'),
            item: any(named: 'item'),
            value: any(named: 'value'),
          ),
        );
        expect(await fixture.offlineQueue.readAll(), isEmpty);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a queued mark the Core refuses for good is dropped and the servant is '
      'told',
      setUp: () async {
        await fixture.offlineQueue.enqueue(
          fixture.queuedMark(opId: 'op-old', value: 1),
        );
        when(
          () => fixture.notebookApi.sendQueuedMark(any()),
        ).thenThrow(const CoreConflictException(message: 'Day closed'));
      },
      build: () => fixture.buildCubit(),
      wait: Duration.zero,
      verify: (cubit) async {
        expect(
          cubit.state,
          isA<ServantNotebookNotified>().having(
            (s) => s.notice,
            'notice',
            isA<QueuedMarksRefused>().having((n) => n.count, 'count', 1),
          ),
        );
        expect(await fixture.offlineQueue.readAll(), isEmpty);
      },
    );
  });
}
