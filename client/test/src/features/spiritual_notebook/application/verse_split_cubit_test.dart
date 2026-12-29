import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_split_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/verse_split_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_group_rules_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/split_choice.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verse_split.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  const splitPath = '/v1/bible/split';
  const pause = Duration(milliseconds: 500);
  const four = SplitChoice(
    book: 'MAT',
    chapter: 5,
    perDay: 4,
    startDate: '2026-12-27',
    weekdays: {CoreWeekday.sunday, CoreWeekday.wednesday},
  );
  const five = SplitChoice(
    book: 'MAT',
    chapter: 5,
    perDay: 5,
    startDate: '2026-12-27',
    weekdays: {CoreWeekday.sunday, CoreWeekday.wednesday},
  );

  FakeCoreReply counted(int verses, String lastDay) => FakeCoreReply(200, {
    'verse_count': verses,
    'last_day': lastDay,
    'days': <Object>[],
  });

  late FakeCoreServer server;
  late Completer<FakeCoreReply> answer;

  setUp(() => server = FakeCoreServer());

  VerseSplitCubit newCubit() =>
      VerseSplitCubit(api: CoreGroupRulesApi(http: server.httpClient));

  void wait(FakeAsync async, Duration time) {
    async
      ..elapse(time)
      ..flushMicrotasks()
      ..elapse(Duration.zero);
  }

  String? perDayAsked(int at) =>
      server.requestsTo(splitPath)[at].uri.queryParameters['per_day'];

  group('VerseSplitCubit', () {
    blocTest<VerseSplitCubit, VerseSplitState>(
      'asks once, after the pause in typing, for the last thing typed',
      setUp: () => server.reply(splitPath, [counted(48, '2027-01-06')]),
      build: newCubit,
      act: (cubit) => fakeAsync((async) {
        cubit.ask(four);
        wait(async, const Duration(milliseconds: 400));
        cubit.ask(five);
        wait(async, const Duration(milliseconds: 400));
        expect(server.requestsTo(splitPath), isEmpty);
        wait(async, const Duration(milliseconds: 100));
      }),
      verify: (cubit) {
        expect(server.requestsTo(splitPath), hasLength(1));
        expect(perDayAsked(0), '5');
        expect(
          cubit.state,
          const VerseSplitCounted(
            five,
            VerseSplit(verseCount: 48, lastDay: '2027-01-06', days: []),
          ),
        );
      },
    );

    blocTest<VerseSplitCubit, VerseSplitState>(
      'the same choice again is not asked again',
      setUp: () => server.reply(splitPath, [counted(48, '2027-01-06')]),
      build: newCubit,
      act: (cubit) => fakeAsync((async) {
        cubit.ask(four);
        wait(async, pause);
        cubit.ask(four);
        wait(async, pause);
      }),
      verify: (_) => expect(server.requestsTo(splitPath), hasLength(1)),
    );

    blocTest<VerseSplitCubit, VerseSplitState>(
      'an incomplete choice asks nothing and drops the pending one',
      build: newCubit,
      act: (cubit) => fakeAsync((async) {
        cubit
          ..ask(four)
          ..ask(null);
        wait(async, pause);
      }),
      verify: (cubit) {
        expect(server.requests, isEmpty);
        expect(cubit.state, const VerseSplitNotAsked());
      },
    );

    blocTest<VerseSplitCubit, VerseSplitState>(
      'an older answer that arrives last changes nothing',
      build: newCubit,
      act: (cubit) => fakeAsync((async) {
        answer = Completer();
        server.reply(splitPath, [answer.future, counted(48, '2027-01-03')]);
        cubit.ask(four);
        wait(async, pause);
        cubit.ask(five);
        wait(async, pause);
        answer.complete(counted(48, '2027-02-01'));
        wait(async, pause);
      }),
      verify: (cubit) => expect(
        cubit.state,
        const VerseSplitCounted(
          five,
          VerseSplit(verseCount: 48, lastDay: '2027-01-03', days: []),
        ),
      ),
    );

    blocTest<VerseSplitCubit, VerseSplitState>(
      'an older failure of the same choice does not beat the newer answer',
      build: newCubit,
      act: (cubit) => fakeAsync((async) {
        final older = Completer<FakeCoreReply>();
        answer = Completer();
        server.reply(splitPath, [older.future, answer.future]);
        cubit.ask(four);
        wait(async, pause);
        cubit
          ..ask(five)
          ..ask(four);
        wait(async, pause);
        older.complete(const FakeCoreReply.offline());
        wait(async, pause);
        answer.complete(counted(48, '2027-01-06'));
        wait(async, pause);
      }),
      verify: (cubit) => expect(
        cubit.state,
        const VerseSplitCounted(
          four,
          VerseSplit(verseCount: 48, lastDay: '2027-01-06', days: []),
        ),
      ),
    );

    blocTest<VerseSplitCubit, VerseSplitState>(
      'an answer to what is no longer typed is dropped',
      build: newCubit,
      act: (cubit) => fakeAsync((async) {
        answer = Completer();
        server.reply(splitPath, [answer.future]);
        cubit.ask(four);
        wait(async, pause);
        cubit.ask(null);
        answer.complete(counted(48, '2027-02-01'));
        wait(async, pause);
      }),
      verify: (cubit) => expect(cubit.state, const VerseSplitNotAsked()),
    );

    blocTest<VerseSplitCubit, VerseSplitState>(
      'a failure can be tried again, and a second tap asks nothing more',
      setUp: () => server.reply(splitPath, [
        const FakeCoreReply.offline(),
        counted(48, '2027-01-06'),
      ]),
      build: newCubit,
      act: (cubit) => fakeAsync((async) {
        cubit.ask(four);
        wait(async, pause);
        expect(cubit.state, isA<VerseSplitFailed>());
        cubit
          ..retry()
          ..retry();
        wait(async, Duration.zero);
      }),
      verify: (cubit) {
        expect(server.requestsTo(splitPath), hasLength(2));
        expect(cubit.state, isA<VerseSplitCounted>());
      },
    );

    blocTest<VerseSplitCubit, VerseSplitState>(
      'an answer after it closed is dropped',
      setUp: () {
        answer = Completer();
        server.reply(splitPath, [answer.future]);
      },
      build: newCubit,
      act: (cubit) async {
        cubit.ask(four);
        await Future<void>.delayed(pause * 1.5);
        await cubit.close();
        answer.complete(counted(48, '2027-02-01'));
      },
      expect: () => [const VerseSplitAsking(four)],
      errors: () => isEmpty,
    );

    blocTest<VerseSplitCubit, VerseSplitState>(
      'nothing is asked once closed during the pause',
      build: newCubit,
      act: (cubit) async {
        cubit.ask(four);
        await cubit.close();
      },
      wait: pause * 1.5,
      verify: (_) => expect(server.requests, isEmpty),
    );
  });
}
