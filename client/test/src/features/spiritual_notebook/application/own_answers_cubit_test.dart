import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/own_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_filter.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answers_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCoreQuestionsApi extends Mock implements CoreQuestionsApi {}

void main() {
  OwnAnswer answer(String day, String key, String text) => OwnAnswer(
    day: day,
    itemKey: key,
    questionText: 'إيه اللي فرحك؟',
    text: text,
    visibility: AnswerVisibility.private,
  );

  final first = answer('2026-12-20', 'q_0a1b2c3d', 'طمأنتني');
  final second = answer('2026-12-02', 'q_0a1b2c3d', 'متخافش');
  final third = answer('2026-11-30', 'q_0a1b2c3d', 'شكرته على بيتي');
  final newest = answer('2026-12-24', 'q_0a1b2c3d', 'فرحت بالعيد');
  const offline = CoreNetworkException(message: 'offline');

  late MockCoreQuestionsApi api;

  setUp(() => api = MockCoreQuestionsApi());

  OwnAnswersCubit build() =>
      OwnAnswersCubit(profileId: 'profile-1', questionsApi: api);

  void answerPage(
    String? cursor,
    List<OwnAnswer> items, {
    String? next,
  }) => when(
    () => api.getOwnAnswers('profile-1', cursor: cursor),
  ).thenAnswer((_) async => OwnAnswersPage(items: items, nextCursor: next));

  void failPage(String? cursor) => when(
    () => api.getOwnAnswers('profile-1', cursor: cursor),
  ).thenAnswer((_) async => throw offline);

  group('OwnAnswersCubit', () {
    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'reads every page, so the count is of all he wrote',
      setUp: () {
        answerPage(null, [first, second], next: 'two');
        answerPage('two', [third]);
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        OwnAnswersLoaded(
          answers: [first, second],
          nextCursor: 'two',
          readStatus: const OwnAnswersReadRunning(),
        ),
        OwnAnswersLoaded(answers: [first, second, third]),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'lists once an answer that two pages give',
      setUp: () {
        answerPage(null, [first, second], next: 'two');
        answerPage('two', [second, third]);
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        OwnAnswersLoaded(
          answers: [first, second],
          nextCursor: 'two',
          readStatus: const OwnAnswersReadRunning(),
        ),
        OwnAnswersLoaded(answers: [first, second, third]),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'asked twice while reading, reads once',
      setUp: () => answerPage(null, [first]),
      build: build,
      act: (cubit) => Future.wait([cubit.load(), cubit.load()]),
      expect: () => [
        OwnAnswersLoaded(answers: [first]),
      ],
      verify: (_) => verify(() => api.getOwnAnswers('profile-1')).called(1),
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'says why when the first page fails',
      setUp: () => failPage(null),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [const OwnAnswersLoadFailed(offline)],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'tried again after the first page failed, loads from the start',
      setUp: () => answerPage(null, [first]),
      build: build,
      seed: () => const OwnAnswersLoadFailed(offline),
      act: (cubit) => cubit.retry(),
      expect: () => [
        const OwnAnswersLoading(),
        OwnAnswersLoaded(answers: [first]),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'keeps what was read when a later page fails',
      setUp: () {
        answerPage(null, [first], next: 'two');
        answerPage('two', [second], next: 'three');
        failPage('three');
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        OwnAnswersLoaded(
          answers: [first],
          nextCursor: 'two',
          readStatus: const OwnAnswersReadRunning(),
        ),
        OwnAnswersLoaded(
          answers: [first, second],
          nextCursor: 'three',
          readStatus: const OwnAnswersReadRunning(),
        ),
        OwnAnswersLoaded(
          answers: [first, second],
          nextCursor: 'three',
          readStatus: const OwnAnswersReadFailed(offline),
        ),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'tried again, reads on from the page that failed',
      setUp: () => answerPage('two', [second]),
      build: build,
      seed: () => OwnAnswersLoaded(
        answers: [first],
        nextCursor: 'two',
        readStatus: const OwnAnswersReadFailed(offline),
      ),
      act: (cubit) => cubit.retry(),
      skip: 1,
      expect: () => [
        OwnAnswersLoaded(answers: [first, second]),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'still offers the rest when trying again fails too',
      setUp: () => failPage('two'),
      build: build,
      seed: () => OwnAnswersLoaded(answers: [first], nextCursor: 'two'),
      act: (cubit) => cubit.retry(),
      expect: () => [
        OwnAnswersLoaded(
          answers: [first],
          nextCursor: 'two',
          readStatus: const OwnAnswersReadRunning(),
        ),
        OwnAnswersLoaded(
          answers: [first],
          nextCursor: 'two',
          readStatus: const OwnAnswersReadFailed(offline),
        ),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'tried twice while reading the rest, asks for it once',
      setUp: () => answerPage('two', [second]),
      build: build,
      seed: () => OwnAnswersLoaded(answers: [first], nextCursor: 'two'),
      act: (cubit) => Future.wait([cubit.retry(), cubit.retry()]),
      skip: 1,
      expect: () => [
        OwnAnswersLoaded(answers: [first, second]),
      ],
      verify: (_) => verify(
        () => api.getOwnAnswers('profile-1', cursor: 'two'),
      ).called(1),
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'stops at a cursor given twice, without calling the list complete',
      setUp: () {
        answerPage(null, [first], next: 'two');
        answerPage('two', [second], next: 'two');
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        OwnAnswersLoaded(
          answers: [first],
          nextCursor: 'two',
          readStatus: const OwnAnswersReadRunning(),
        ),
        OwnAnswersLoaded(answers: [first, second], nextCursor: 'two'),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'tried again after reading again failed, reads the whole list, so a '
      'changed answer shows its new words',
      setUp: () => answerPage('three', [third]),
      build: build,
      seed: () => OwnAnswersLoaded(
        answers: [first],
        nextCursor: 'three',
        readStatus: const OwnAnswersReadFailed(offline),
      ),
      act: (cubit) async {
        failPage(null);
        await cubit.reload();
        answerPage(null, [answer('2026-12-20', 'q_0a1b2c3d', 'اتغيرت')]);
        await cubit.retry();
      },
      verify: (cubit) => expect(
        cubit.state,
        OwnAnswersLoaded(
          answers: [answer('2026-12-20', 'q_0a1b2c3d', 'اتغيرت')],
        ),
      ),
    );

    late Completer<OwnAnswersPage> held;

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'closed between two pages, reads no further and says nothing',
      setUp: () {
        held = Completer();
        when(
          () => api.getOwnAnswers('profile-1'),
        ).thenAnswer((_) => held.future);
      },
      build: build,
      act: (cubit) async {
        final loading = cubit.load();
        await cubit.close();
        held.complete(OwnAnswersPage(items: [first], nextCursor: 'two'));
        await loading;
      },
      expect: () => const <OwnAnswersState>[],
      verify: (_) => verifyNever(
        () => api.getOwnAnswers('profile-1', cursor: 'two'),
      ),
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'read again, keeps the answers shown until the new ones arrive',
      setUp: () => answerPage(null, [newest, first]),
      build: build,
      seed: () => OwnAnswersLoaded(answers: [first]),
      act: (cubit) => cubit.load(),
      expect: () => [
        OwnAnswersLoaded(
          answers: [first],
          readStatus: const OwnAnswersReadRunning(),
        ),
        OwnAnswersLoaded(answers: [newest, first]),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'keeps all that was there when reading again fails part way',
      setUp: () {
        answerPage(null, [newest], next: 'two');
        failPage('two');
      },
      build: build,
      seed: () => OwnAnswersLoaded(answers: [first, second]),
      act: (cubit) => cubit.load(),
      skip: 1,
      expect: () => [
        OwnAnswersLoaded(
          answers: [first, second],
          readStatus: const OwnAnswersReadFailed(
            offline,
            isOfTheWholeList: true,
          ),
        ),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'keeps the chip and the words he chose while it was reading again',
      setUp: () {
        held = Completer();
        when(
          () => api.getOwnAnswers('profile-1'),
        ).thenAnswer((_) => held.future);
      },
      build: build,
      seed: () => OwnAnswersLoaded(answers: [first]),
      act: (cubit) async {
        final loading = cubit.load();
        cubit
          ..filterBy(OwnAnswersFilter.verses)
          ..search('طمأن');
        held.complete(OwnAnswersPage(items: [newest, first]));
        await loading;
      },
      skip: 3,
      expect: () => [
        OwnAnswersLoaded(
          answers: [newest, first],
          filter: OwnAnswersFilter.verses,
          query: 'طمأن',
        ),
      ],
    );

    blocTest<OwnAnswersCubit, OwnAnswersState>(
      'reloaded during a read, reads once more so a new answer is not missed',
      setUp: () {
        held = Completer();
        final pages = [
          held.future,
          Future.value(OwnAnswersPage(items: [newest, first])),
        ];
        when(
          () => api.getOwnAnswers('profile-1'),
        ).thenAnswer((_) => pages.removeAt(0));
      },
      build: build,
      act: (cubit) async {
        final loading = cubit.load();
        final reloading = cubit.reload();
        held.complete(OwnAnswersPage(items: [first]));
        await Future.wait([loading, reloading]);
      },
      skip: 2,
      expect: () => [
        OwnAnswersLoaded(answers: [newest, first]),
      ],
    );
  });
}
