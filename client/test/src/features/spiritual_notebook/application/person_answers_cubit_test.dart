import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

void main() {
  const path = '/v1/people/person-1/answers';

  late FakeCoreServer server;

  FakeCoreReply page(List<String> days, {String? next}) => FakeCoreReply(200, {
    'items': [
      for (final day in days)
        {'day': day, 'shared': true, 'text': 'إجابة $day'},
    ],
    'next_cursor': ?next,
  });

  List<String?> cursorsAsked() => [
    for (final request in server.requestsTo(path))
      request.uri.queryParameters['cursor'],
  ];

  List<String> daysOf(PersonAnswersState state) => [
    for (final answer in (state as PersonAnswersLoaded).answers) answer.day,
  ];

  setUp(() => server = FakeCoreServer());

  PersonAnswersCubit build() => PersonAnswersCubit(
    personRef: 'person-1',
    questionsApi: CoreQuestionsApi(http: server.httpClient),
  );

  group('PersonAnswersCubit', () {
    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'reads his first page once, however often it is asked to load',
      setUp: () => server.reply(path, [
        page(['2026-12-21'], next: 'two'),
      ]),
      build: build,
      act: (cubit) async {
        await Future.wait([cubit.load(), cubit.load()]);
        await cubit.load();
      },
      verify: (cubit) {
        expect(cursorsAsked(), [null]);
        expect(daysOf(cubit.state), ['2026-12-21']);
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'hides his answers when the Core has questions off',
      setUp: () => server.reply(path, [
        FakeCoreReply.error(403, 'feature_disabled'),
      ]),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(cubit.state, const PersonAnswersHidden()),
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'keeps them hidden through a pull that asks and one that cannot ask',
      setUp: () => server.reply(path, [
        FakeCoreReply.error(403, 'feature_disabled'),
        FakeCoreReply.error(403, 'feature_disabled'),
        const FakeCoreReply.offline(),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.reload();
        await cubit.reload();
      },
      expect: () => const [PersonAnswersLoading(), PersonAnswersHidden()],
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'shows them on a pull once the Core has questions on again',
      setUp: () => server.reply(path, [
        FakeCoreReply.error(403, 'feature_disabled'),
        page(['2026-12-21']),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.reload();
      },
      verify: (cubit) => expect(daysOf(cubit.state), ['2026-12-21']),
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'asks for nothing where his answers are not asked for',
      build: () => PersonAnswersCubit(
        personRef: 'person-1',
        areAnswersAsked: () => false,
        questionsApi: CoreQuestionsApi(http: server.httpClient),
      ),
      act: (cubit) async {
        await cubit.load();
        await cubit.reload();
        await cubit.loadMore();
      },
      expect: () => const <PersonAnswersState>[],
      verify: (cubit) {
        expect(cubit.state, const PersonAnswersHidden());
        expect(server.requestsTo(path), isEmpty);
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'reads again after a first read that failed',
      setUp: () => server.reply(path, [
        const FakeCoreReply.offline(),
        page(['2026-12-21']),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.load();
      },
      verify: (cubit) => expect(daysOf(cubit.state), ['2026-12-21']),
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'puts the next page under what shows, asking once for two taps',
      setUp: () => server.reply(path, [
        page(['2026-12-21'], next: 'two'),
        page(['2026-12-14']),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await Future.wait([cubit.loadMore(), cubit.loadMore()]);
        await cubit.loadMore();
      },
      verify: (cubit) {
        expect(cursorsAsked(), [null, 'two']);
        expect(daysOf(cubit.state), ['2026-12-21', '2026-12-14']);
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'keeps what shows and says why when the next page fails',
      setUp: () => server.reply(path, [
        page(['2026-12-21'], next: 'two'),
        const FakeCoreReply.offline(),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.loadMore();
      },
      verify: (cubit) {
        expect(
          cubit.state,
          isA<PersonAnswersMoreFailed>().having(
            (state) => state.error,
            'error',
            isA<CoreNetworkException>(),
          ),
        );
        expect(daysOf(cubit.state), ['2026-12-21']);
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'drops what shows when he may no longer be followed',
      setUp: () => server.reply(path, [
        page(['2026-12-21'], next: 'two'),
        FakeCoreReply.error(403, 'forbidden'),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.loadMore();
      },
      verify: (cubit) => expect(cubit.state, isA<PersonAnswersLoadFailed>()),
    );

    final held = Completer<FakeCoreReply>();
    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'keeps what shows while it reads again, then shows what it read',
      setUp: () => server.reply(path, [
        page(['2026-12-21']),
        held.future,
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        final again = cubit.reload();
        await pumpEventQueue();
        expect(daysOf(cubit.state), ['2026-12-21']);
        held.complete(page(['2026-12-22']));
        await again;
      },
      verify: (cubit) => expect(daysOf(cubit.state), ['2026-12-22']),
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'says every failure to read again, the same one twice too',
      setUp: () => server.reply(path, [
        page(['2026-12-21']),
        const FakeCoreReply.offline(),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.reload();
        await cubit.reload();
      },
      skip: 2,
      expect: () => [
        isA<PersonAnswersReloading>(),
        isA<PersonAnswersReloadFailed>(),
        isA<PersonAnswersReloading>(),
        isA<PersonAnswersReloadFailed>(),
      ],
    );

    final onItsWay = Completer<FakeCoreReply>();
    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'asks and says nothing more once closed with a pull waiting',
      setUp: () => server.reply(path, [
        page(['2026-12-21'], next: 'two'),
        onItsWay.future,
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        final more = cubit.loadMore();
        final pull = cubit.reload();
        await cubit.close();
        onItsWay.complete(page(['2026-12-14']));
        await Future.wait([more, pull]);
        await cubit.load();
      },
      verify: (_) => expect(cursorsAsked(), [null, 'two']),
    );
  });
}
