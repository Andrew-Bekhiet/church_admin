import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/open_answer_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/open_answer_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../support/servant_notebook_cubit_fixture.dart';

void main() {
  const answer = OwnAnswer(
    day: '2026-12-20',
    itemKey: 'q_00000001',
    questionText: 'سؤال قديم',
    text: 'طمأنتني',
    visibility: AnswerVisibility.private,
  );
  const other = OwnAnswer(
    day: '2026-12-02',
    itemKey: 'q_00000001',
    questionText: 'سؤال قديم',
    text: 'متخافش',
    visibility: AnswerVisibility.private,
  );
  DayView dayWith(List<Map<String, Object?>> items, {bool editable = true}) =>
      DayView.fromJson({
        'day': '2026-12-20',
        'editable': editable,
        'items': items,
      });
  const item = <String, Object?>{
    'key': 'q_00000001',
    'question': {'text': 'سؤال النهارده'},
    'answer': {'text': 'طمأنتني', 'question_text': 'سؤال قديم'},
  };

  late MockCoreNotebookApi api;

  setUp(() => api = MockCoreNotebookApi());

  OpenAnswerCubit build() =>
      OpenAnswerCubit(profileId: 'profile-1', notebookApi: api);

  void dayIs(DayView day) => when(
    () => api.getDay('profile-1', '2026-12-20'),
  ).thenAnswer((_) async => day);

  group('OpenAnswerCubit', () {
    for (final editable in [true, false]) {
      blocTest<OpenAnswerCubit, OpenAnswerState>(
        'takes the question as its day holds it, editable: $editable',
        setUp: () => dayIs(dayWith([item], editable: editable)),
        build: build,
        act: (cubit) => cubit.readQuestionOf(answer),
        verify: (cubit) {
          final question = (cubit.state as OpenAnswerReady).question;
          expect(
            (question.day, question.itemKey, question.isEditable),
            ('2026-12-20', 'q_00000001', editable),
          );
          expect(question.seen.text, 'سؤال قديم');
          expect(question.answer?.text, 'طمأنتني');
        },
      );
    }

    for (final (name, items) in const [
      ('the item is no longer in the day', <Map<String, Object?>>[]),
      (
        'the item holds neither a question nor an answer',
        [
          <String, Object?>{'key': 'q_00000001'},
        ],
      ),
    ]) {
      blocTest<OpenAnswerCubit, OpenAnswerState>(
        'says the question is gone when $name',
        setUp: () => dayIs(dayWith(items)),
        build: build,
        act: (cubit) => cubit.readQuestionOf(answer),
        verify: (cubit) => expect(cubit.state, const OpenAnswerGone()),
      );
    }

    blocTest<OpenAnswerCubit, OpenAnswerState>(
      'says why the day could not be read',
      setUp: () => when(() => api.getDay('profile-1', '2026-12-20')).thenAnswer(
        (_) async => throw const CoreNetworkException(message: 'offline'),
      ),
      build: build,
      act: (cubit) => cubit.readQuestionOf(answer),
      verify: (cubit) => expect(
        cubit.state,
        const OpenAnswerFailed(CoreNetworkException(message: 'offline')),
      ),
    );

    blocTest<OpenAnswerCubit, OpenAnswerState>(
      'reads one day for two taps',
      setUp: () => dayIs(dayWith([item])),
      build: build,
      act: (cubit) =>
          (cubit.readQuestionOf(answer), cubit.readQuestionOf(answer)).wait,
      verify: (_) =>
          verify(() => api.getDay('profile-1', '2026-12-20')).called(1),
    );

    late Completer<DayView> held;

    blocTest<OpenAnswerCubit, OpenAnswerState>(
      'opens the second answer chosen, though the first day arrives last',
      setUp: () {
        held = Completer();
        when(
          () => api.getDay('profile-1', '2026-12-20'),
        ).thenAnswer((_) => held.future);
        when(() => api.getDay('profile-1', '2026-12-02')).thenAnswer(
          (_) async => DayView.fromJson(const {
            'day': '2026-12-02',
            'editable': true,
            'items': [item],
          }),
        );
      },
      build: build,
      act: (cubit) async {
        final first = cubit.readQuestionOf(answer);
        await cubit.readQuestionOf(other);
        held.complete(dayWith([item]));
        await first;
      },
      verify: (cubit) => expect(
        (cubit.state as OpenAnswerReady).question.day,
        '2026-12-02',
      ),
    );

    blocTest<OpenAnswerCubit, OpenAnswerState>(
      'opens again after he came back',
      setUp: () => dayIs(dayWith([item])),
      build: build,
      act: (cubit) async {
        await cubit.readQuestionOf(answer);
        cubit.forgetQuestion();
        await cubit.readQuestionOf(answer);
      },
      verify: (cubit) {
        expect(cubit.state, isA<OpenAnswerReady>());
        verify(() => api.getDay('profile-1', '2026-12-20')).called(2);
      },
    );

    blocTest<OpenAnswerCubit, OpenAnswerState>(
      'a day read after it closed changes nothing',
      setUp: () {
        held = Completer();
        when(
          () => api.getDay('profile-1', '2026-12-20'),
        ).thenAnswer((_) => held.future);
      },
      build: build,
      act: (cubit) async {
        final opening = cubit.readQuestionOf(answer);
        await cubit.close();
        held.complete(dayWith([item]));
        await opening;
      },
      expect: () => const [OpenAnswerReading(answer)],
    );
  });
}
