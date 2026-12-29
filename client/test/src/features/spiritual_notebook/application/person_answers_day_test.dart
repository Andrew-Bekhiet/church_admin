import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/day_answers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/person_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_core_server.dart';

/// The answers of one day, read out of a member's answers.
void main() {
  const path = '/v1/people/person-1/answers';
  const day = '2026-12-10';
  final asked = DayView.fromJson(const {
    'day': day,
    'items': [
      {
        'key': 'q_0a1b2c3d',
        'type': 'check',
        'target': 1,
        'value': 1,
        'question': {
          'text': 'اتعلمت إيه؟',
          'answer_kind': 'text',
          'visibility': 'shared',
          'counts_in_points': false,
        },
      },
    ],
  });

  late FakeCoreServer server;

  FakeCoreReply page(List<String> days, {String? next}) => FakeCoreReply(200, {
    'items': [
      for (final answered in days)
        {
          'day': answered,
          'item_key': 'q_0a1b2c3d',
          'shared': true,
          'text': 'إجابة $answered',
        },
    ],
    'next_cursor': ?next,
  });

  List<String?> cursorsAsked() => [
    for (final request in server.requestsTo(path))
      request.uri.queryParameters['cursor'],
  ];

  DayAnswers? answersOf(PersonAnswersCubit cubit) =>
      cubit.state.answersFor(asked);

  setUp(() => server = FakeCoreServer());

  PersonAnswersCubit build() => PersonAnswersCubit(
    personRef: 'person-1',
    questionsApi: CoreQuestionsApi(http: server.httpClient),
  );

  Future<void> read(PersonAnswersCubit cubit, {bool Function()? isWanted}) =>
      cubit.readAnswersOf(asked, isWanted: isWanted ?? () => true);

  group('Reading back to a day', () {
    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'asks for nothing where his answers are not asked for',
      build: () => PersonAnswersCubit(
        personRef: 'person-1',
        areAnswersAsked: () => false,
        questionsApi: CoreQuestionsApi(http: server.httpClient),
      ),
      act: read,
      expect: () => const <PersonAnswersState>[],
      verify: (_) => expect(server.requestsTo(path), isEmpty),
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'follows the pages until one reaches an older day',
      setUp: () => server.reply(path, [
        page(['2026-12-20'], next: 'two'),
        page(['2026-12-10'], next: 'three'),
        page(['2026-12-09'], next: 'four'),
      ]),
      build: build,
      act: read,
      verify: (cubit) {
        expect(cursorsAsked(), [null, 'two', 'three']);
        expect(answersOf(cubit), isA<DayAnswersSettled>());
        expect(answersOf(cubit)?.found.map((answer) => answer.text), [
          'إجابة 2026-12-10',
        ]);
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'stops at four pages and says the day is beyond them',
      setUp: () => server.reply(path, [
        page(['2026-12-20'], next: 'two'),
        page(['2026-12-19'], next: 'three'),
        page(['2026-12-18'], next: 'four'),
        page(['2026-12-17'], next: 'five'),
        page(['2026-12-10']),
      ]),
      build: build,
      act: (cubit) async {
        await read(cubit);
        await read(cubit);
      },
      verify: (cubit) {
        expect(cursorsAsked(), [null, 'two', 'three', 'four']);
        expect(answersOf(cubit), isA<DayAnswersOutOfReach>());
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'asks for no further page once nobody waits for it',
      setUp: () => server.reply(path, [
        page(['2026-12-20'], next: 'two'),
      ]),
      build: build,
      act: (cubit) => read(cubit, isWanted: () => false),
      verify: (_) => expect(cursorsAsked(), [null]),
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'reads nothing again for a day already read',
      setUp: () => server.reply(path, [
        page(['2026-12-10', '2026-12-09']),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await read(cubit);
      },
      verify: (_) => expect(cursorsAsked(), [null]),
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'reads again when what was read before lacks an answered question',
      setUp: () => server.reply(path, [
        page(['2026-12-09']),
        page(['2026-12-10', '2026-12-09']),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await read(cubit);
      },
      verify: (cubit) {
        expect(cursorsAsked(), [null, null]);
        expect(answersOf(cubit)?.found, hasLength(1));
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'says a later page failed',
      setUp: () => server.reply(path, [
        page(['2026-12-20'], next: 'two'),
        const FakeCoreReply.offline(),
      ]),
      build: build,
      act: read,
      verify: (cubit) {
        expect(answersOf(cubit), const DayAnswersFailed(canRetry: true));
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'asks for a failed page again when told to',
      setUp: () => server.reply(path, [
        page(['2026-12-20'], next: 'two'),
        const FakeCoreReply.offline(),
        page(['2026-12-10']),
      ]),
      build: build,
      act: (cubit) async {
        await read(cubit);
        await read(cubit);
      },
      verify: (cubit) {
        expect(cursorsAsked(), [null, 'two', 'two']);
        expect(answersOf(cubit), isA<DayAnswersSettled>());
      },
    );

    late Completer<FakeCoreReply> later;

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'waits for a pull on its way instead of reading once more after it',
      setUp: () {
        later = Completer();
        server.reply(path, [
          page(['2026-12-09']),
          later.future,
        ]);
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        final pull = cubit.reload();
        await pumpEventQueue();
        final reading = read(cubit);
        later.complete(page(['2026-12-10', '2026-12-09']));
        await (pull, reading).wait;
      },
      verify: (cubit) {
        expect(cursorsAsked(), [null, null]);
        expect(answersOf(cubit)?.found, hasLength(1));
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'reads back again to a later page that a pull on its way drops',
      setUp: () {
        later = Completer();
        server.reply(path, [
          page(['2026-12-20'], next: 'two'),
          page(['2026-12-10', '2026-12-09'], next: 'three'),
          later.future,
          page(['2026-12-10', '2026-12-09'], next: 'three'),
        ]);
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.loadMore();
        final pull = cubit.reload();
        await pumpEventQueue();
        final reading = read(cubit);
        later.complete(page(['2026-12-20'], next: 'two'));
        await (pull, reading).wait;
      },
      verify: (cubit) {
        expect(cursorsAsked(), [null, 'two', null, 'two']);
        expect(answersOf(cubit), isA<DayAnswersSettled>());
        expect(answersOf(cubit)?.found, hasLength(1));
      },
    );

    blocTest<PersonAnswersCubit, PersonAnswersState>(
      'does not ask again after the Core refused him',
      setUp: () => server.reply(path, [
        FakeCoreReply.error(403, 'forbidden'),
      ]),
      build: build,
      act: (cubit) async {
        await read(cubit);
        await read(cubit);
      },
      verify: (cubit) {
        expect(cursorsAsked(), [null]);
        expect(answersOf(cubit), const DayAnswersFailed(canRetry: false));
      },
    );
  });

  group('The answers of a day', () {
    test('are only those of the questions the day says he answered', () {
      final shown = PersonAnswersLoaded(
        answers: [
          for (final key in ['q_0a1b2c3d', 'q_0a1b2c3e'])
            FollowedAnswer.fromJson({
              'day': day,
              'item_key': key,
              'shared': true,
              'text': 'إجابة $key',
            }),
        ],
      );

      final found = shown.answersFor(asked).found;

      expect(found.map((answer) => answer.text), ['إجابة q_0a1b2c3d']);
    });

    test('at the read limit are not the same state as before it', () {
      expect(
        const PersonAnswersLoaded(answers: [], pagesRead: 4),
        isNot(const PersonAnswersLoaded(answers: [])),
      );
    });
  });
}
