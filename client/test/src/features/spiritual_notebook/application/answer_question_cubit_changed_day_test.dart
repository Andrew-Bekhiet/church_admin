import 'package:bloc_test/bloc_test.dart';
import 'package:church_admin/src/core/logging/application/services/logging_service.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_cubit.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_core_server.dart';

void main() {
  const day = '2026-12-10';
  const id = AnswerDraftId(
    profileId: 'profile-1',
    day: day,
    itemKey: 'q_0a1b2c3d',
  );
  const dayPath = '/v1/profiles/profile-1/days/$day';
  const answerPath = '$dayPath/answers/q_0a1b2c3d';
  const asked = 'موقف حسّيت فيه بربنا؟';
  const words = AnswerDraft(text: 'في القداس');

  Map<String, Object?> dayJson({
    String question = asked,
    String visibility = 'shared',
    String? answered,
    bool editable = true,
    bool isGone = false,
  }) => {
    'day': day,
    'editable': editable,
    'items': [
      if (!isGone)
        {
          'key': 'q_0a1b2c3d',
          'type': 'check',
          'target': 1,
          'value': answered == null ? 0 : 1,
          'question': {
            'text': question,
            'answer_kind': 'text',
            'visibility': visibility,
          },
          if (answered != null)
            'answer': {
              'text': answered,
              'visibility': visibility,
              'question_text': asked,
            },
        },
    ],
  };

  late FakeCoreServer server;
  late AnswerDraftStore drafts;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = FakeCoreServer();
    drafts = AnswerDraftStore(loggingService: LoggingService.I);
  });

  AnswerQuestionCubit build({DayAnswer? answer, bool isEditable = true}) =>
      AnswerQuestionCubit(
        profileId: 'profile-1',
        question: QuestionToAnswer(
          day: day,
          itemKey: 'q_0a1b2c3d',
          seen: const SeenQuestion(
            text: asked,
            visibility: AnswerVisibility.shared,
          ),
          answerKind: AnswerKind.text,
          answer: answer,
          isEditable: isEditable,
        ),
        questionsApi: CoreQuestionsApi(http: server.httpClient),
        notebookApi: CoreNotebookApi(http: server.httpClient),
        drafts: drafts,
      );

  const offline = FakeCoreReply.offline();
  FakeCoreReply saved(String text) =>
      FakeCoreReply(200, dayJson(answered: text));
  final conflict = FakeCoreReply.error(409, 'conflict');

  Future<void> send(AnswerQuestionCubit cubit, String text) async {
    await cubit.load();
    cubit.edit(AnswerDraft(text: text));
    await cubit.save();
  }

  Map<String, dynamic> bodyOf(int request) =>
      server.requestsTo(answerPath)[request].data as Map<String, dynamic>;

  Future<AnswerDraft?> kept() async => (await drafts.read(id))?.draft;

  group('AnswerQuestionCubit saving', () {
    void madePrivateMeanwhile() => server
      ..reply(answerPath, [conflict, saved('في القداس')])
      ..reply(dayPath, [FakeCoreReply(200, dayJson(visibility: 'private'))]);

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'a question made private meanwhile is shown as private',
      setUp: madePrivateMeanwhile,
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) {
        expect(cubit.state, isA<AnswerQuestionChanged>());
        expect(
          cubit.state.page.question.seen.visibility,
          AnswerVisibility.private,
        );
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'saving again after he saw it is private says so to the Core',
      setUp: madePrivateMeanwhile,
      build: build,
      act: (cubit) async {
        await send(cubit, words.text);
        await cubit.save();
      },
      verify: (_) {
        expect(bodyOf(1)['seen_visibility'], 'private');
        expect(bodyOf(1)['op_id'], isNot(bodyOf(0)['op_id']));
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'a day that closed while he wrote keeps the words and takes no more',
      setUp: () => server
        ..reply(answerPath, [conflict])
        ..reply(dayPath, [FakeCoreReply(200, dayJson(editable: false))]),
      build: build,
      act: (cubit) async {
        await send(cubit, words.text);
        await send(cubit, 'كلام تاني');
      },
      verify: (cubit) async {
        expect(cubit.state, isA<AnswerQuestionDayClosed>());
        expect(cubit.state.page.draft, words);
        expect(await kept(), words);
        expect(server.requestsTo(answerPath), hasLength(1));
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'a day that came back closed with other words takes no more',
      setUp: () => server.reply(answerPath, [
        FakeCoreReply(200, dayJson(answered: 'من التاني', editable: false)),
      ]),
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) async {
        expect(cubit.state, isA<AnswerQuestionDayClosed>());
        expect(cubit.state.page.newerAnswer?.text, 'من التاني');
        expect(await kept(), words);
      },
    );

    const notAQuestion = FakeCoreReply(422, {
      'error': {
        'code': 'validation_failed',
        'message': 'This is not a question of that day',
      },
    });

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'a question taken off the day while he wrote is told as gone',
      setUp: () => server
        ..reply(answerPath, [notAQuestion])
        ..reply(dayPath, [FakeCoreReply(200, dayJson(isGone: true))]),
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) async {
        expect(cubit.state, isA<AnswerQuestionGone>());
        expect(await kept(), words);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'another refusal with the question still there says the Core words',
      setUp: () => server
        ..reply(answerPath, [notAQuestion])
        ..reply(dayPath, [FakeCoreReply(200, dayJson())]),
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) => expect(
        cubit.state,
        isA<AnswerQuestionSaveFailed>().having(
          (state) => state.error,
          'error',
          isA<CoreValidationException>(),
        ),
      ),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'a conflict with nothing changed is a failure that keeps what the Core '
      'said',
      setUp: () => server
        ..reply(answerPath, [
          const FakeCoreReply(409, {
            'error': {'code': 'conflict', 'message': 'op_id already used'},
          }),
        ])
        ..reply(dayPath, [FakeCoreReply(200, dayJson())]),
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) => expect(
        cubit.state,
        isA<AnswerQuestionSaveFailed>().having(
          (state) => state.error.toString(),
          'error',
          contains('op_id already used'),
        ),
      ),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'a day that cannot be read after a conflict keeps the words',
      setUp: () => server
        ..reply(answerPath, [conflict])
        ..reply(dayPath, [offline]),
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) async {
        expect(cubit.state, isA<AnswerQuestionSaveFailed>());
        expect(await kept(), words);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'an answer saved elsewhere since a lost reply is shown before he '
      'replaces it',
      setUp: () => server.reply(answerPath, [offline, saved('من التاني')]),
      build: build,
      act: (cubit) async {
        await send(cubit, words.text);
        await cubit.save();
      },
      verify: (cubit) {
        expect(cubit.state, isA<AnswerQuestionNotHeld>());
        expect(cubit.state.page.newerAnswer?.text, 'من التاني');
        expect(cubit.state.page.draft, words);
      },
    );
  });
}
