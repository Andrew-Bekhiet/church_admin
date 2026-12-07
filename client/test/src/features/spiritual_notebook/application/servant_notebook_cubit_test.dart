import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockCoreNotebookApi extends Mock implements CoreNotebookApi {}

class MockSpiritualNotebookBootstrapCubit
    extends MockCubit<SpiritualNotebookBootstrapState>
    implements SpiritualNotebookBootstrapCubit {}

void main() {
  setUpAll(() {
    registerFallbackValue(
      QueuedMark(
        opId: 'fallback',
        profileId: 'fallback',
        day: '2000-01-01',
        item: 'fallback',
        value: 0,
        createdAt: DateTime.utc(2000),
      ),
    );
  });

  group('ServantNotebookCubit', () {
    // 9:00 UTC is 11:00 in Cairo: the same day.
    final fixedNow = DateTime.utc(2026, 12, 1, 9);
    const day = '2026-12-01';
    const profile = CoreProfile(
      id: 'profile-1',
      displayName: 'مينا',
      role: CoreProfileRole.self,
      features: {CoreFeature.notebook},
      pinProtected: false,
    );
    const prime = DayItem(
      key: 'prayer_prime',
      type: CoreItemType.check,
      target: 1,
      value: 0,
      core: true,
    );
    final progress = ProgressSnapshot.fromJson(const {});
    final initialDay = DayView(
      day: day,
      editable: true,
      complete: false,
      items: const [prime],
      progress: progress,
    );
    final tickedDay = DayView(
      day: day,
      editable: true,
      complete: false,
      items: [
        DayItem(
          key: prime.key,
          type: prime.type,
          target: prime.target,
          value: 1,
          core: prime.core,
        ),
      ],
      progress: progress,
    );
    final serverDay = DayView(
      day: day,
      editable: true,
      complete: true,
      items: tickedDay.items,
      progress: progress,
    );
    const medals = MedalCollection(earned: [], locked: []);
    const serverError = CoreServerException(
      code: 'internal_error',
      message: 'Down',
      statusCode: 500,
    );

    late MockCoreNotebookApi notebookApi;
    late MockSpiritualNotebookBootstrapCubit bootstrap;
    late OfflineMarkQueue offlineQueue;
    late StreamController<bool> connectivity;

    QueuedMark queuedMark({required String opId, required int value}) =>
        QueuedMark(
          opId: opId,
          profileId: profile.id,
          day: day,
          item: prime.key,
          value: value,
          createdAt: fixedNow,
        );

    ServantNotebookCubit buildCubit() => withClock(
      Clock.fixed(fixedNow),
      () => ServantNotebookCubit(
        notebookApi: notebookApi,
        offlineQueue: offlineQueue,
        bootstrap: bootstrap,
        connectivity: connectivity.stream,
      ),
    );

    void stubMark({
      required int value,
      required Future<DayView> Function() answer,
    }) => when(
      () => notebookApi.markItem(
        profileId: profile.id,
        day: day,
        opId: any(named: 'opId'),
        item: prime.key,
        value: value,
      ),
    ).thenAnswer((_) => answer());

    Future<void> markPrime(ServantNotebookCubit cubit, int value) async {
      await pumpEventQueue();
      await withClock(
        Clock.fixed(fixedNow),
        () => cubit.markItem(itemKey: prime.key, value: value),
      );
    }

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      notebookApi = MockCoreNotebookApi();
      bootstrap = MockSpiritualNotebookBootstrapCubit();
      offlineQueue = OfflineMarkQueue();
      connectivity = StreamController<bool>.broadcast();
      whenListen(
        bootstrap,
        const Stream<SpiritualNotebookBootstrapState>.empty(),
        initialState: const SpiritualNotebookBootstrapLoaded(
          cohorts: [],
          profile: profile,
        ),
      );
      when(
        () => bootstrap.load(force: any(named: 'force')),
      ).thenAnswer((_) async {});
      when(
        () => notebookApi.getDay(profile.id, day),
      ).thenAnswer((_) async => initialDay);
      when(
        () => notebookApi.getDayRange(
          profile.id,
          from: any(named: 'from'),
          to: any(named: 'to'),
        ),
      ).thenAnswer((_) async => const []);
      when(
        () => notebookApi.getMedals(profile.id),
      ).thenAnswer((_) async => medals);
      when(
        () => notebookApi.sendQueuedMark(any()),
      ).thenAnswer((_) async => serverDay);
    });

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'loads today in Cairo for the bootstrap profile',
      build: buildCubit,
      act: (_) => pumpEventQueue(),
      verify: (cubit) => expect(
        cubit.state,
        ServantNotebookLoaded(
          selectedDay: day,
          dayView: initialDay,
          weekDays: const [],
          medals: medals,
        ),
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'the week strip asks for the six days before today in Cairo',
      build: buildCubit,
      act: (_) => pumpEventQueue(),
      verify: (_) => verify(
        () => notebookApi.getDayRange(
          profile.id,
          from: '2026-11-25',
          to: day,
        ),
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a profile with the notebook off loads nothing',
      setUp: () => whenListen(
        bootstrap,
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
      build: buildCubit,
      expect: () => const <ServantNotebookState>[],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'loading sends the marks kept offline before it asks for the day',
      setUp: () => offlineQueue.enqueue(queuedMark(opId: 'op-old', value: 1)),
      build: buildCubit,
      wait: Duration.zero,
      verify: (_) async {
        verifyInOrder([
          () =>
              notebookApi.sendQueuedMark(queuedMark(opId: 'op-old', value: 1)),
          () => notebookApi.getDay(profile.id, day),
        ]);
        expect(await offlineQueue.readAll(), isEmpty);
      },
    );

    tearDown(() => connectivity.close());

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'marks kept offline go out when the network comes back',
      build: buildCubit,
      act: (cubit) async {
        connectivity.add(false);
        await pumpEventQueue();
        await offlineQueue.enqueue(queuedMark(opId: 'op-old', value: 1));
        connectivity.add(true);
        await pumpEventQueue();
      },
      verify: (cubit) async {
        verify(
          () =>
              notebookApi.sendQueuedMark(queuedMark(opId: 'op-old', value: 1)),
        ).called(1);
        expect(await offlineQueue.readAll(), isEmpty);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a day picked while another is loading wins over the older answer',
      build: buildCubit,
      act: (cubit) async {
        const olderDay = '2026-11-30';
        final slowDay = Completer<DayView>();
        when(
          () => notebookApi.getDay(profile.id, olderDay),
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
            progress: progress,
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
      'marking an item shows it at once, then the Core answer',
      setUp: () => stubMark(value: 1, answer: () async => serverDay),
      build: buildCubit,
      act: (cubit) => markPrime(cubit, 1),
      skip: 2,
      expect: () => [
        ServantNotebookLoaded(
          selectedDay: day,
          dayView: tickedDay,
          weekDays: const [],
          medals: medals,
        ),
        ServantNotebookLoaded(
          selectedDay: day,
          dayView: serverDay,
          weekDays: const [],
          medals: medals,
        ),
      ],
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'two quick taps on one item leave the Core with the latest one',
      build: buildCubit,
      act: (cubit) async {
        // The Core sets the value each request carries when it arrives.
        int? coreValue;
        final slowNetwork = Completer<void>();
        stubMark(
          value: 1,
          answer: () async {
            await slowNetwork.future;
            coreValue = 1;

            return tickedDay;
          },
        );
        stubMark(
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
      setUp: () => stubMark(
        value: 1,
        answer: () async => DayView.fromJson(const {
          'day': day,
          'editable': true,
          'progress': {'streak': 15, 'streak_milestone': 15},
        }),
      ),
      build: buildCubit,
      act: (cubit) => markPrime(cubit, 1),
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
      setUp: () => stubMark(
        value: 1,
        answer: () => Future.error(const CoreForbiddenException(message: 'No')),
      ),
      build: buildCubit,
      act: (cubit) async {
        await markPrime(cubit, 1);
        await markPrime(cubit, 1);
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
      setUp: () => stubMark(
        value: 1,
        answer: () =>
            Future.error(const CoreNetworkException(message: 'Offline')),
      ),
      build: buildCubit,
      act: (cubit) => markPrime(cubit, 1),
      verify: (cubit) async {
        final sentOpId =
            verify(
                  () => notebookApi.markItem(
                    profileId: profile.id,
                    day: day,
                    opId: captureAny(named: 'opId'),
                    item: prime.key,
                    value: 1,
                  ),
                ).captured.single
                as String;
        final queued = await offlineQueue.readAll();
        expect(queued.single.opId, sentOpId);
        expect(queued.single.value, 1);
        expect((cubit.state as ServantNotebookLoaded).queuedMarksCount, 1);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'an older tap that loses its network after a newer tap on the same item '
      'is not queued',
      build: buildCubit,
      act: (cubit) async {
        final olderTap = Completer<DayView>();
        stubMark(value: 1, answer: () => olderTap.future);
        stubMark(value: 0, answer: () async => initialDay);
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
      verify: (_) async => expect(await offlineQueue.readAll(), isEmpty),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'while marks wait offline, a newer mark for the same item replaces the '
      'queued one, so the older value never reaches the Core',
      setUp: () {
        when(
          () => notebookApi.sendQueuedMark(any()),
        ).thenThrow(const CoreNetworkException(message: 'Offline'));
      },
      build: buildCubit,
      act: (cubit) async {
        await pumpEventQueue();
        await offlineQueue.enqueue(queuedMark(opId: 'op-offline', value: 1));
        when(
          () => notebookApi.sendQueuedMark(any()),
        ).thenAnswer((_) async => initialDay);
        await markPrime(cubit, 0);
      },
      verify: (_) async {
        verifyNever(
          () => notebookApi.sendQueuedMark(
            queuedMark(opId: 'op-offline', value: 1),
          ),
        );
        verifyNever(
          () => notebookApi.markItem(
            profileId: any(named: 'profileId'),
            day: any(named: 'day'),
            opId: any(named: 'opId'),
            item: any(named: 'item'),
            value: any(named: 'value'),
          ),
        );
        expect(await offlineQueue.readAll(), isEmpty);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a queued mark the Core refuses for good is dropped and the servant is '
      'told',
      setUp: () async {
        await offlineQueue.enqueue(queuedMark(opId: 'op-old', value: 1));
        when(
          () => notebookApi.sendQueuedMark(any()),
        ).thenThrow(const CoreConflictException(message: 'Day closed'));
      },
      build: buildCubit,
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
        expect(await offlineQueue.readAll(), isEmpty);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a notebook turned off while open hides itself and reloads the profile',
      setUp: () => when(
        () => notebookApi.getDay(profile.id, day),
      ).thenThrow(const CoreFeatureDisabledException(message: 'Off')),
      build: buildCubit,
      wait: Duration.zero,
      verify: (cubit) {
        expect(cubit.state, isA<ServantNotebookFeatureDisabled>());
        verify(() => bootstrap.load(force: true)).called(1);
      },
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a first load that fails says why',
      setUp: () => when(
        () => notebookApi.getDay(profile.id, day),
      ).thenThrow(serverError),
      build: buildCubit,
      wait: Duration.zero,
      verify: (cubit) => expect(
        cubit.state,
        const ServantNotebookLoadFailed(selectedDay: day, error: serverError),
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a sacrament records today in Cairo once, however often it is tapped',
      setUp: () {
        final recorded = Completer<SacramentResult>();
        when(
          () => notebookApi.recordSacrament(
            profileId: profile.id,
            opId: any(named: 'opId'),
            kind: SacramentKind.communion.wire,
            date: day,
          ),
        ).thenAnswer((_) => recorded.future);
        Timer.run(
          () => recorded.complete(
            const SacramentResult(kind: 'communion', date: day, source: 'self'),
          ),
        );
      },
      build: buildCubit,
      act: (cubit) async {
        await pumpEventQueue();
        await withClock(Clock.fixed(fixedNow), () async {
          final first = cubit.recordSacrament(SacramentKind.communion);
          await cubit.recordSacrament(SacramentKind.communion);
          await first;
        });
      },
      verify: (cubit) {
        expect(
          cubit.state,
          isA<ServantNotebookNotified>().having(
            (s) => s.notice,
            'notice',
            isA<SacramentRecorded>(),
          ),
        );
        verify(
          () => notebookApi.recordSacrament(
            profileId: profile.id,
            opId: any(named: 'opId'),
            kind: SacramentKind.communion.wire,
            date: day,
          ),
        ).called(1);
      },
    );

    for (final (name, lostAnswer) in const <(String, CoreApiException)>[
      ('no network', CoreNetworkException(message: 'Offline')),
      ('a server error', serverError),
    ]) {
      blocTest<ServantNotebookCubit, ServantNotebookState>(
        'a sacrament retried after $name reuses its op_id',
        setUp: () {
          int calls = 0;
          when(
            () => notebookApi.recordSacrament(
              profileId: profile.id,
              opId: any(named: 'opId'),
              kind: SacramentKind.confession.wire,
              date: day,
            ),
          ).thenAnswer((_) async {
            calls++;
            if (calls == 1) throw lostAnswer;

            return const SacramentResult(
              kind: 'confession',
              date: day,
              source: 'self',
            );
          });
        },
        build: buildCubit,
        act: (cubit) async {
          await pumpEventQueue();
          await withClock(Clock.fixed(fixedNow), () async {
            await cubit.recordSacrament(SacramentKind.confession);
            await cubit.recordSacrament(SacramentKind.confession);
          });
        },
        verify: (_) {
          final opIds = verify(
            () => notebookApi.recordSacrament(
              profileId: profile.id,
              opId: captureAny(named: 'opId'),
              kind: SacramentKind.confession.wire,
              date: day,
            ),
          ).captured;
          expect(opIds, hasLength(2));
          expect(opIds.toSet(), hasLength(1));
        },
      );
    }
  });
}
