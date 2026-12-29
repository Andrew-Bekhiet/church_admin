import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_answers_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/cohort_answers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/person_directory_resolver.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cohort_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/resolved_person_info.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/fake_core_server.dart';

class MockPersonDirectoryResolver extends Mock
    implements PersonDirectoryResolver {}

void main() {
  const path = '/v1/cohorts/cohort-1/answers';
  const question = CohortQuestion(
    key: 'q_00000001',
    question: RuleQuestion(
      text: 'إيه اللي اتعلمته؟',
      answerKind: AnswerKind.text,
      visibility: AnswerVisibility.shared,
      countsInPoints: true,
    ),
    weekdays: {CoreWeekday.sunday, CoreWeekday.tuesday},
    ruleId: 'rule-1',
    cohortName: 'رابعة',
  );
  const sunday = CairoDay(year: 2026, month: 12, day: 20);
  const tuesday = CairoDay(year: 2026, month: 12, day: 22);
  final tuesdayNoon = Clock.fixed(DateTime.utc(2026, 12, 22, 10));

  late FakeCoreServer server;
  late MockPersonDirectoryResolver resolver;

  FakeCoreReply answersOf(
    String day, {
    List<Map<String, Object?>> items = const [],
  }) => FakeCoreReply(200, {
    'day': day,
    'counts': {'answered': items.length, 'shared': 0, 'not_yet': 4},
    'items': items,
  });

  List<String> daysAsked() => [
    for (final request in server.requestsTo(path))
      '${request.uri.queryParameters['day']}',
  ];

  setUpAll(() => registerFallbackValue(<String>[]));

  setUp(() {
    server = FakeCoreServer();
    resolver = MockPersonDirectoryResolver();
    when(() => resolver.resolveAll(any())).thenAnswer((_) async => const {});
  });

  CohortAnswersCubit build({
    CohortQuestion asked = question,
    Clock? clock,
  }) => withClock(
    clock ?? tuesdayNoon,
    () => CohortAnswersCubit(
      cohortId: 'cohort-1',
      question: asked,
      questionsApi: CoreQuestionsApi(http: server.httpClient),
      resolver: resolver,
    ),
  );

  group('CohortAnswersCubit', () {
    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'reads the question and today of the cohort',
      setUp: () => server.reply(path, [answersOf('2026-12-22')]),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(
        server.requestsTo(path).single.uri.queryParameters,
        {'item_key': 'q_00000001', 'day': '2026-12-22'},
      ),
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'names each who answered from the Core or else from the directory, and '
      'leaves out a name neither has',
      setUp: () {
        server.reply(path, [
          answersOf(
            '2026-12-22',
            items: [
              {'person_ref': 'core:1', 'display_name': 'يوسف'},
              {'person_ref': '5512'},
              {'person_ref': '7001'},
            ],
          ),
        ]);
        when(() => resolver.resolveAll(any())).thenAnswer(
          (_) async => {
            '5512': const ResolvedPersonInfo(
              personRef: '5512',
              displayName: 'ماركو',
            ),
            '7001': ResolvedPersonInfo.unresolved('7001'),
          },
        );
      },
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect((cubit.state as CohortAnswersLoaded).names, {
        'core:1': 'يوسف',
        '5512': 'ماركو',
      }),
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'shows the answers without names when the directory fails',
      setUp: () {
        server.reply(path, [
          answersOf(
            '2026-12-22',
            items: [
              {'person_ref': '5512'},
            ],
          ),
        ]);
        when(
          () => resolver.resolveAll(any()),
        ).thenThrow(Exception('directory'));
      },
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        final loaded = cubit.state as CohortAnswersLoaded;

        expect(loaded.answers.items.single.personRef, '5512');
        expect(loaded.names, isEmpty);
      },
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'ends failed, with the day asked for, when the Core refuses',
      setUp: () => server.reply(path, [FakeCoreReply.error(404, 'not_found')]),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) => expect(
        cubit.state,
        isA<CohortAnswersLoadFailed>()
            .having((state) => state.day, 'day', tuesday)
            .having(
              (state) => state.error,
              'error',
              isA<CoreNotFoundException>(),
            ),
      ),
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'the day before is the last day that asks the question',
      setUp: () => server.reply(path, [answersOf('2026-12-20')]),
      build: build,
      act: (cubit) => withClock(tuesdayNoon, cubit.showDayBefore),
      verify: (cubit) => expect(cubit.state.day, sunday),
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'opens on the last day that asked when today does not',
      build: () => build(
        clock: Clock.fixed(DateTime.utc(2026, 12, 23, 10)),
      ),
      verify: (cubit) => expect(cubit.state.day, tuesday),
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'takes every day for a question with no weekday the app knows',
      setUp: () => server.reply(path, [answersOf('2026-12-21')]),
      build: () => build(
        asked: CohortQuestion.fromJson(const {
          'key': 'q_00000001',
          'question': {'text': 'إيه اللي اتعلمته؟'},
          'weekdays': [9],
        }),
      ),
      act: (cubit) => withClock(tuesdayNoon, cubit.showDayBefore),
      verify: (cubit) => expect(
        cubit.state.day,
        const CairoDay(year: 2026, month: 12, day: 21),
      ),
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'asks nothing for a day after today',
      build: build,
      act: (cubit) => withClock(tuesdayNoon, cubit.showDayAfter),
      expect: () => <CohortAnswersState>[],
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      "today is Cairo's at the moment, not at the opening",
      setUp: () => server.reply(path, [answersOf('2026-12-27')]),
      build: build,
      act: (cubit) => withClock(
        Clock.fixed(DateTime.utc(2026, 12, 27, 10)),
        cubit.showDayAfter,
      ),
      verify: (cubit) => expect(daysAsked(), ['2026-12-27']),
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'does not read again a day already read in this visit',
      setUp: () => server.reply(path, [
        answersOf('2026-12-22'),
        answersOf('2026-12-20'),
      ]),
      build: build,
      act: (cubit) => withClock(tuesdayNoon, () async {
        await cubit.load();
        await cubit.showDayBefore();
        await cubit.showDayAfter();
      }),
      verify: (cubit) {
        expect(daysAsked(), ['2026-12-22', '2026-12-20']);
        expect(
          cubit.state,
          isA<CohortAnswersLoaded>().having(
            (state) => state.answers.day,
            'day',
            '2026-12-22',
          ),
        );
      },
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'reads the day again when asked to',
      setUp: () => server.reply(path, [
        answersOf('2026-12-22'),
        answersOf(
          '2026-12-22',
          items: [
            {'person_ref': '5512'},
          ],
        ),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.reload();
      },
      verify: (cubit) => expect(
        (cubit.state as CohortAnswersLoaded).answers.items,
        hasLength(1),
      ),
    );

    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'reads a day that failed again',
      setUp: () => server.reply(path, [
        const FakeCoreReply.offline(),
        answersOf('2026-12-22'),
      ]),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.load();
      },
      verify: (cubit) => expect(cubit.state, isA<CohortAnswersLoaded>()),
    );

    final held = Completer<FakeCoreReply>();
    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'asks only for the day wanted last once the read on its way is back',
      setUp: () => server.reply(path, [
        held.future,
        answersOf('2026-12-13'),
      ]),
      build: build,
      act: (cubit) => withClock(tuesdayNoon, () async {
        final first = cubit.showDayBefore();
        await cubit.showDayBefore();
        await cubit.showDayBefore();
        held.complete(answersOf('2026-12-20'));
        await first;
      }),
      verify: (cubit) {
        expect(daysAsked(), ['2026-12-20', '2026-12-13']);
        expect((cubit.state as CohortAnswersLoaded).answers.day, '2026-12-13');
      },
    );

    final leftBehind = Completer<FakeCoreReply>();
    blocTest<CohortAnswersCubit, CohortAnswersState>(
      'shows a day already read at once, and a late answer for the day left '
      'behind changes nothing',
      setUp: () => server.reply(path, [
        answersOf('2026-12-22'),
        leftBehind.future,
      ]),
      build: build,
      act: (cubit) => withClock(tuesdayNoon, () async {
        await cubit.load();
        final first = cubit.showDayBefore();
        await cubit.showDayAfter();
        expect((cubit.state as CohortAnswersLoaded).answers.day, '2026-12-22');
        leftBehind.complete(answersOf('2026-12-20'));
        await first;
      }),
      verify: (cubit) => expect(cubit.state.day, tuesday),
    );
  });
}
