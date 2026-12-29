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
  const terce = ServantNotebookCubitFixture.terce;
  const refusal = CoreConflictException(message: 'Day closed');
  const offline = CoreNetworkException(message: 'Offline');
  final fixedNow = ServantNotebookCubitFixture.fixedNow;
  final initialDay = ServantNotebookCubitFixture.initialDay;
  final serverDay = ServantNotebookCubitFixture.serverDay;
  const bothItemsDay = ServantNotebookCubitFixture.bothItemsDay;
  const yesterday = '2026-11-30';
  final yesterdayView = DayView(
    day: yesterday,
    editable: true,
    complete: false,
    items: const [prime],
    progress: ServantNotebookCubitFixture.progress,
  );

  late ServantNotebookCubitFixture fixture;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    fixture = ServantNotebookCubitFixture()..stubLoading();
  });

  tearDown(() => fixture.dispose());

  /// Picks yesterday, ticks «صلاة باكر» of the day still shown while
  /// yesterday loads, lets yesterday load, then has the Core [answer] the
  /// tick; with [answerBeforeLoad], the answer comes before yesterday.
  Future<void> markWhileYesterdayLoads(
    ServantNotebookCubit cubit, {
    required void Function(Completer<DayView> tick) answer,
    bool answerBeforeLoad = false,
  }) async {
    final yesterdayLoad = Completer<DayView>();
    final tick = Completer<DayView>();
    when(
      () => fixture.notebookApi.getDay(profile.id, yesterday),
    ).thenAnswer((_) => yesterdayLoad.future);
    fixture.stubMark(value: 1, answer: () => tick.future);
    await pumpEventQueue();
    final load = withClock(
      Clock.fixed(fixedNow),
      () => cubit.sendQueuedMarksThenLoadDay(yesterday),
    );
    final mark = withClock(
      Clock.fixed(fixedNow),
      () => cubit.markItem(itemKey: prime.key, value: 1),
    );
    await pumpEventQueue();
    if (answerBeforeLoad) {
      answer(tick);
      await pumpEventQueue();
    }
    yesterdayLoad.complete(yesterdayView);
    await load;
    if (!answerBeforeLoad) answer(tick);
    await mark;
  }

  /// Ticks «صلاة باكر», then «صلاة الساعة الثالثة» before the Core answers
  /// either; [primeTick] and [terceTick] are its answers. Completes once
  /// both are answered.
  Future<void> tickPrimeThenTerce(
    ServantNotebookCubit cubit, {
    required Future<DayView> primeTick,
    required Future<DayView> terceTick,
  }) {
    fixture
      ..stubMark(value: 1, answer: () => primeTick)
      ..stubMark(itemKey: terce.key, value: 1, answer: () => terceTick);

    return withClock(
      Clock.fixed(fixedNow),
      () => (
        cubit.markItem(itemKey: prime.key, value: 1),
        cubit.markItem(itemKey: terce.key, value: 1),
      ).wait,
    );
  }

  group('ServantNotebookCubit answers that come late', () {
    final yesterdayShown = ServantNotebookLoaded(
      selectedDay: yesterday,
      dayView: yesterdayView,
      weekDays: const [],
      today: ServantNotebookCubitFixture.today,
    );
    final showsDayLeftUnderDayPicked = predicate<ServantNotebookState>(
      (state) =>
          state is ServantNotebookLoaded &&
          state is! ServantNotebookReloading &&
          state.selectedDay != state.dayView.day,
      'a day shown under another day picked, not while that one loads',
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'the answer to a mark on the day left keeps the day picked since shown',
      build: () => fixture.buildCubit(),
      act: (cubit) => markWhileYesterdayLoads(
        cubit,
        answer: (tick) => tick.complete(serverDay),
      ),
      verify: (cubit) => expect(cubit.state, yesterdayShown),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a refusal of a mark on the day left keeps the day picked since shown',
      build: () => fixture.buildCubit(),
      act: (cubit) => markWhileYesterdayLoads(
        cubit,
        answer: (tick) => tick.completeError(refusal),
      ),
      verify: (cubit) => expect(cubit.state, yesterdayShown),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark on the day left while another day loads keeps it shown as '
      'loading',
      build: () => fixture.buildCubit(),
      act: (cubit) => markWhileYesterdayLoads(
        cubit,
        answer: (tick) => tick.complete(serverDay),
      ),
      expect: () => everyElement(isNot(showsDayLeftUnderDayPicked)),
    );

    for (final (name, answer) in [
      (
        'a streak reached',
        (Completer<DayView> tick) => tick.complete(
          DayView.fromJson(const {
            'day': day,
            'editable': true,
            'progress': {'streak': 15, 'streak_milestone': 15},
          }),
        ),
      ),
      ('a refusal', (Completer<DayView> tick) => tick.completeError(refusal)),
    ]) {
      blocTest<ServantNotebookCubit, ServantNotebookState>(
        '$name for a mark on the day left, before the day picked loads, keeps '
        'the day left shown as loading',
        build: () => fixture.buildCubit(),
        act: (cubit) => markWhileYesterdayLoads(
          cubit,
          answer: answer,
          answerBeforeLoad: true,
        ),
        expect: () => everyElement(isNot(showsDayLeftUnderDayPicked)),
      );
    }

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark kept offline that the Core refuses while another day loads '
      'keeps the day left shown as loading',
      setUp: () {
        fixture.stubMark(value: 1, answer: () => Future.error(offline));
        when(
          () => fixture.notebookApi.getDay(profile.id, yesterday),
        ).thenAnswer((_) async => yesterdayView);
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        final queuedSend = Completer<DayView>();
        when(
          () => fixture.notebookApi.sendQueuedMark(any()),
        ).thenAnswer((_) => queuedSend.future);
        fixture.connectivity.add(false);
        await fixture.mark(cubit, 1);
        fixture.connectivity.add(true);
        await pumpEventQueue();
        final load = withClock(
          Clock.fixed(fixedNow),
          () => cubit.sendQueuedMarksThenLoadDay(yesterday),
        );
        await pumpEventQueue();
        queuedSend.completeError(refusal);
        await load;
      },
      expect: () => everyElement(isNot(showsDayLeftUnderDayPicked)),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'marks kept offline that go out while another day loads leave the day '
      'left as it was until the day picked loads',
      setUp: () {
        fixture.stubMark(value: 1, answer: () => Future.error(offline));
        when(
          () => fixture.notebookApi.getDay(profile.id, yesterday),
        ).thenAnswer((_) async => yesterdayView);
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await fixture.mark(cubit, 1);
        await withClock(
          Clock.fixed(fixedNow),
          () => cubit.sendQueuedMarksThenLoadDay(yesterday),
        );
      },
      expect: () => everyElement(isNot(showsDayLeftUnderDayPicked)),
      verify: (cubit) => expect(cubit.state, yesterdayShown),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'the answer to a mark made before the day loads again leaves the day '
      'as it loaded',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        final tick = Completer<DayView>();
        fixture.stubMark(value: 1, answer: () => tick.future);
        await pumpEventQueue();
        final mark = withClock(
          Clock.fixed(fixedNow),
          () => cubit.markItem(itemKey: prime.key, value: 1),
        );
        await pumpEventQueue();
        await withClock(Clock.fixed(fixedNow), cubit.refresh);
        tick.complete(serverDay);
        await mark;
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantNotebookLoaded>().having(
          (s) => s.dayView,
          'day',
          initialDay,
        ),
      ),
    );

    for (final (name, tickAnswered, shown) in [
      (
        'the answer to a mark made while the day loads again stays shown '
            'when the day read before it loads',
        true,
        serverDay,
      ),
      (
        'a mark made while the day loads again stays drawn once the day has '
            'loaded',
        false,
        ServantNotebookCubitFixture.tickedDay,
      ),
    ]) {
      blocTest<ServantNotebookCubit, ServantNotebookState>(
        name,
        build: () => fixture.buildCubit(),
        act: (cubit) async {
          final reload = Completer<DayView>();
          final tick = Completer<DayView>();
          fixture.stubMark(value: 1, answer: () => tick.future);
          await pumpEventQueue();
          when(
            () => fixture.notebookApi.getDay(profile.id, day),
          ).thenAnswer((_) => reload.future);
          final refresh = withClock(Clock.fixed(fixedNow), cubit.refresh);
          await pumpEventQueue();
          unawaited(
            withClock(
              Clock.fixed(fixedNow),
              () => cubit.markItem(itemKey: prime.key, value: 1),
            ),
          );
          await pumpEventQueue();
          if (tickAnswered) tick.complete(serverDay);
          await pumpEventQueue();
          // The Core read the day before it took the tick.
          reload.complete(initialDay);
          await refresh;
        },
        verify: (cubit) => expect(
          cubit.state,
          isA<ServantNotebookLoaded>().having((s) => s.dayView, 'day', shown),
        ),
      );
    }
  });

  group('ServantNotebookCubit marks on two items answered out of order', () {
    setUp(
      () => when(
        () => fixture.notebookApi.getDay(profile.id, day),
      ).thenAnswer((_) async => bothItemsDay()),
    );

    for (final (order, terceAnswersFirst) in const [
      ('before', false),
      ('after', true),
    ]) {
      blocTest<ServantNotebookCubit, ServantNotebookState>(
        'a mark the Core refuses says why and is taken back, $order the '
        'answer to an item ticked after it',
        build: () => fixture.buildCubit(),
        act: (cubit) async {
          final primeTick = Completer<DayView>();
          final terceTick = Completer<DayView>();
          await pumpEventQueue();
          unawaited(
            tickPrimeThenTerce(
              cubit,
              primeTick: primeTick.future,
              terceTick: terceTick.future,
            ),
          );
          await pumpEventQueue();
          if (terceAnswersFirst) {
            terceTick.complete(bothItemsDay(terceValue: 1));
            await pumpEventQueue();
          }
          primeTick.completeError(refusal);
          await pumpEventQueue();
        },
        verify: (cubit) => expect(
          cubit.state,
          isA<ServantNotebookNotified>()
              .having((s) => s.dayView, 'day', bothItemsDay(terceValue: 1))
              .having(
                (s) => s.notice,
                'notice',
                isA<ServantActionFailed>().having(
                  (n) => n.error,
                  'error',
                  refusal,
                ),
              ),
        ),
      );
    }

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'the answer to another item keeps a mark still waiting for its own '
      'answer shown',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        final terceTick = Completer<DayView>();
        await pumpEventQueue();
        unawaited(
          tickPrimeThenTerce(
            cubit,
            primeTick: Completer<DayView>().future,
            terceTick: terceTick.future,
          ),
        );
        await pumpEventQueue();
        // The Core took «صلاة الساعة الثالثة» before «صلاة باكر».
        terceTick.complete(bothItemsDay(terceValue: 1));
        await pumpEventQueue();
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantNotebookLoaded>().having(
          (s) => s.dayView,
          'day',
          bothItemsDay(primeValue: 1, terceValue: 1),
        ),
      ),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'an answer written before a mark the Core has answered since leaves '
      'the newer day shown',
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        final primeTick = Completer<DayView>();
        final terceTick = Completer<DayView>();
        await pumpEventQueue();
        final ticks = tickPrimeThenTerce(
          cubit,
          primeTick: primeTick.future,
          terceTick: terceTick.future,
        );
        await pumpEventQueue();
        // The Core took «صلاة الساعة الثالثة» first, then «صلاة باكر»,
        // which completed the day; the first answer comes last.
        primeTick.complete(
          bothItemsDay(primeValue: 1, terceValue: 1, complete: true),
        );
        await pumpEventQueue();
        terceTick.complete(bothItemsDay(terceValue: 1));
        await ticks;
      },
      verify: (cubit) => expect(
        cubit.state,
        isA<ServantNotebookLoaded>().having(
          (s) => s.dayView,
          'day',
          bothItemsDay(primeValue: 1, terceValue: 1, complete: true),
        ),
      ),
    );
  });
}
