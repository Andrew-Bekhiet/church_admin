import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/servant_notebook_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/queued_mark.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const day = ServantNotebookCubitFixture.day;
  const profile = ServantNotebookCubitFixture.profile;
  const prime = ServantNotebookCubitFixture.prime;
  const terce = ServantNotebookCubitFixture.terce;
  const bothItemsDay = ServantNotebookCubitFixture.bothItemsDay;
  const offline = CoreNetworkException(message: 'Offline');
  const refusal = CoreConflictException(message: 'Day closed');
  final fixedNow = ServantNotebookCubitFixture.fixedNow;

  late ServantNotebookCubitFixture fixture;

  setUpAll(ServantNotebookCubitFixture.registerFallbacks);

  setUp(() {
    fixture = ServantNotebookCubitFixture()..stubLoading();
    when(
      () => fixture.notebookApi.getDay(profile.id, day),
    ).thenAnswer((_) async => bothItemsDay());
  });

  tearDown(() => fixture.dispose());

  /// The Core answers a queued mark of an item in [answers] with its day,
  /// and refuses any other for good.
  void stubQueuedMarks(Map<String, DayView> answers) =>
      when(
        () => fixture.notebookApi.sendQueuedMark(any()),
      ).thenAnswer((invocation) async {
        final mark = invocation.positionalArguments.single as QueuedMark;
        if (answers[mark.item] case final answer?) return answer;
        throw refusal;
      });

  Matcher showsDay(DayView day) =>
      isA<ServantNotebookLoaded>().having((s) => s.dayView, 'day', day);

  group('ServantNotebookCubit answers to marks kept offline', () {
    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark kept offline that the Core refuses when another item goes out '
      'behind it is taken back',
      setUp: () {
        fixture.stubMark(value: 1, answer: () => Future.error(offline));
        stubQueuedMarks({terce.key: bothItemsDay(terceValue: 1)});
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await fixture.mark(cubit, 1);
        await fixture.mark(cubit, 1, itemKey: terce.key);
      },
      verify: (cubit) =>
          expect(cubit.state, showsDay(bothItemsDay(terceValue: 1))),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark kept offline that the Core refuses once the network is back is '
      'taken back',
      setUp: () {
        fixture.stubMark(value: 1, answer: () => Future.error(offline));
        stubQueuedMarks(const {});
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        fixture.connectivity.add(false);
        await fixture.mark(cubit, 1);
        fixture.connectivity.add(true);
        await pumpEventQueue();
      },
      verify: (cubit) => expect(cubit.state, showsDay(bothItemsDay())),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'two marks that go out together behind one kept offline each get their '
      'own answer or refusal',
      setUp: () {
        fixture.stubMark(value: 1, answer: () => Future.error(offline));
        stubQueuedMarks({prime.key: bothItemsDay()});
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await fixture.mark(cubit, 1);
        // «صلاة باكر» taken back and «صلاة الساعة الثالثة» ticked at once:
        // the Core takes the first and refuses the second.
        await withClock(
          Clock.fixed(fixedNow),
          () => (
            cubit.markItem(itemKey: prime.key, value: 0),
            cubit.markItem(itemKey: terce.key, value: 1),
          ).wait,
        );
      },
      verify: (cubit) => expect(cubit.state, showsDay(bothItemsDay())),
    );

    blocTest<ServantNotebookCubit, ServantNotebookState>(
      'a mark sent again from the offline queue leaves the day loaded since '
      'as it is',
      setUp: () async {
        // The Core took the tick, then another item, but its first answer
        // was lost, so the tick waits offline to be sent again.
        await fixture.offlineQueue.enqueue(
          fixture.queuedMark(opId: 'op-lost', value: 1),
        );
        when(
          () => fixture.notebookApi.getDay(profile.id, day),
        ).thenAnswer((_) async => bothItemsDay(primeValue: 1, terceValue: 1));
        int sends = 0;
        when(() => fixture.notebookApi.sendQueuedMark(any())).thenAnswer((
          _,
        ) async {
          sends++;
          if (sends == 1) throw offline;

          // A mark sent again is answered with the day it first wrote.
          return bothItemsDay(primeValue: 1);
        });
      },
      build: () => fixture.buildCubit(),
      act: (cubit) async {
        await pumpEventQueue();
        fixture.connectivity
          ..add(false)
          ..add(true);
        await pumpEventQueue();
      },
      verify: (cubit) => expect(
        cubit.state,
        showsDay(bothItemsDay(primeValue: 1, terceValue: 1)),
      ),
    );
  });
}
