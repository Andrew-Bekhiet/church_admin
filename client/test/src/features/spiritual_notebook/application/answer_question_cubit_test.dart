import 'dart:async';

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

  Future<void> send(AnswerQuestionCubit cubit, String text) async {
    await cubit.load();
    cubit.edit(AnswerDraft(text: text));
    await cubit.save();
  }

  Map<String, dynamic> bodyOf(int request) =>
      server.requestsTo(answerPath)[request].data as Map<String, dynamic>;

  Future<AnswerDraft?> kept() async => (await drafts.read(id))?.draft;

  group('AnswerQuestionCubit saving', () {
    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'an answer the Core holds is saved and leaves nothing on the phone',
      setUp: () => server.reply(answerPath, [saved('في القداس')]),
      build: build,
      act: (cubit) => send(cubit, '  في القداس\r\n'),
      verify: (cubit) async {
        expect(cubit.state, isA<AnswerQuestionSaved>());
        expect(await kept(), isNull);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'an answer of 200 with other words is not saved and keeps his',
      setUp: () => server.reply(answerPath, [saved('كلام قديم')]),
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) async {
        expect(cubit.state, isA<AnswerQuestionNotHeld>());
        expect(await kept(), words);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'the same words after a lost answer go under the same op_id',
      setUp: () => server.reply(answerPath, [offline, saved('في القداس')]),
      build: build,
      act: (cubit) async {
        await send(cubit, words.text);
        await cubit.save();
      },
      verify: (_) => expect(bodyOf(1)['op_id'], bodyOf(0)['op_id']),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'a letter changed after a lost answer takes a new op_id',
      setUp: () => server.reply(answerPath, [offline]),
      build: build,
      act: (cubit) async {
        await send(cubit, 'في القداس');
        await send(cubit, 'في القداسه');
      },
      verify: (_) => expect(bodyOf(1)['op_id'], isNot(bodyOf(0)['op_id'])),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'going back to words already sent takes a new op_id',
      setUp: () => server.reply(answerPath, [offline]),
      build: build,
      act: (cubit) async {
        await send(cubit, 'أ');
        await send(cubit, 'ب');
        await send(cubit, 'أ');
      },
      verify: (_) => expect(bodyOf(2)['op_id'], isNot(bodyOf(0)['op_id'])),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'no net keeps the words and says the save failed',
      setUp: () => server.reply(answerPath, [offline]),
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) async {
        expect(
          cubit.state,
          isA<AnswerQuestionSaveFailed>().having(
            (state) => state.error,
            'error',
            isA<CoreNetworkException>(),
          ),
        );
        expect(await kept(), words);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'a refused answer keeps the words',
      setUp: () => server.reply(answerPath, [
        FakeCoreReply.error(422, 'validation_failed'),
      ]),
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) async {
        expect(cubit.state, isA<AnswerQuestionSaveFailed>());
        expect(await kept(), words);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'what was over the field is sent with the words',
      setUp: () => server.reply(answerPath, [saved('في القداس')]),
      build: () => build(
        answer: const DayAnswer(
          text: 'قديم',
          visibility: AnswerVisibility.shared,
          questionText: asked,
        ),
      ),
      act: (cubit) => send(cubit, words.text),
      verify: (_) {
        expect(bodyOf(0)['seen_question'], asked);
        expect(bodyOf(0)['seen_visibility'], 'shared');
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'a second save and typing do nothing while one is on its way',
      build: build,
      act: (cubit) async {
        final reply = Completer<FakeCoreReply>();
        server.reply(answerPath, [reply.future]);
        await cubit.load();
        cubit.edit(words);
        final first = cubit.save();
        final second = cubit.save();
        cubit.edit(const AnswerDraft(text: 'كلام تاني'));
        reply.complete(saved('في القداس'));
        await (first, second).wait;
      },
      verify: (cubit) {
        expect(cubit.state, isA<AnswerQuestionSaved>());
        expect(cubit.state.page.draft, words);
        expect(server.requestsTo(answerPath), hasLength(1));
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'an empty answer is not sent',
      build: build,
      act: (cubit) => send(cubit, '  \n '),
      verify: (cubit) {
        expect(cubit.state, isA<AnswerQuestionInvalid>());
        expect(server.requests, isEmpty);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'an answer past the limit is not sent, and stays to be shortened',
      build: build,
      act: (cubit) => send(cubit, 'أ' * (DayAnswer.maxTextLength + 1)),
      verify: (cubit) {
        expect(cubit.state, isA<AnswerQuestionInvalid>());
        expect(cubit.state.isOpen, isTrue);
        expect(server.requests, isEmpty);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'what he writes after a save is kept as written over the saved words',
      setUp: () => server.reply(answerPath, [saved('في القداس')]),
      build: build,
      act: (cubit) async {
        await send(cubit, 'في القداس ');
        cubit.edit(const AnswerDraft(text: 'في القداس وبعده'));
      },
      verify: (_) async {
        final stored = await drafts.read(id);
        expect(stored?.draft.text, 'في القداس وبعده');
        expect(stored?.base, const AnswerDraft(text: 'في القداس'));
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'other words held for a reader who changed are told as a change',
      setUp: () => server.reply(answerPath, [
        FakeCoreReply(
          200,
          dayJson(answered: 'من التاني', visibility: 'private'),
        ),
      ]),
      build: build,
      act: (cubit) => send(cubit, words.text),
      verify: (cubit) async {
        expect(cubit.state, isA<AnswerQuestionChanged>());
        expect(cubit.state.page.newerAnswer?.text, 'من التاني');
        expect(await kept(), words);
      },
    );
  });

  blocTest<AnswerQuestionCubit, AnswerQuestionState>(
    'his words are not in what the app prints of its states',
    build: build,
    act: (cubit) async {
      await cubit.load();
      cubit.edit(const AnswerDraft(text: 'كلام خاص'));
    },
    verify: (cubit) => expect(
      '${cubit.state} ${cubit.state.page} ${cubit.state.page.draft} '
      '${cubit.state.page.stored}',
      isNot(contains('كلام خاص')),
    ),
  );
}
