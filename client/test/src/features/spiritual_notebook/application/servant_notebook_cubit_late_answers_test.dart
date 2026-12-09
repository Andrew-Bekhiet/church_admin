import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/church_admin.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const profile = ServantNotebookCubitFixture.profile;
  const prime = ServantNotebookCubitFixture.prime;
  final fixedNow = ServantNotebookCubitFixture.fixedNow;
  final serverDay = ServantNotebookCubitFixture.serverDay;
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
  /// tick.
  Future<void> markWhileYesterdayLoads(
    ServantNotebookCubit cubit, {
    required void Function(Completer<DayView> tick) answer,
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
    yesterdayLoad.complete(yesterdayView);
    await load;
    answer(tick);
    await mark;
  }

  group('ServantNotebookCubit answers that come late', () {
    final yesterdayShown = ServantNotebookLoaded(
      selectedDay: yesterday,
      dayView: yesterdayView,
      weekDays: const [],
      today: ServantNotebookCubitFixture.today,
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
        answer: (tick) => tick.completeError(
          const CoreConflictException(message: 'Day closed'),
        ),
      ),
      verify: (cubit) => expect(cubit.state, yesterdayShown),
    );
  });
}
