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
  const answerPath = '/v1/profiles/profile-1/days/$day/answers/q_0a1b2c3d';
  const asked = 'موقف حسّيت فيه بربنا؟';
  const words = AnswerDraft(text: 'في القداس');

  Map<String, Object?> dayJson({required String answered}) => {
    'day': day,
    'editable': true,
    'items': [
      {
        'key': 'q_0a1b2c3d',
        'type': 'check',
        'target': 1,
        'value': 1,
        'question': {
          'text': asked,
          'answer_kind': 'text',
          'visibility': 'shared',
        },
        'answer': {
          'text': answered,
          'visibility': 'shared',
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

  FakeCoreReply saved(String text) =>
      FakeCoreReply(200, dayJson(answered: text));

  Future<AnswerDraft?> kept() async => (await drafts.read(id))?.draft;

  late Completer<FakeCoreReply> reply;
  late Future<void> save;

  Future<void> startSaving(AnswerQuestionCubit cubit) async {
    reply = Completer<FakeCoreReply>();
    server.reply(answerPath, [reply.future]);
    await cubit.load();
    cubit.edit(words);
    save = cubit.save();
  }

  group('AnswerQuestionCubit leaving during a save', () {
    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'an answer that lands after he left keeps his words on the phone',
      build: build,
      act: (cubit) async {
        await startSaving(cubit);
        await cubit.close();
        reply.complete(saved('في القداس'));
        await save;
      },
      verify: (_) async => expect(await kept(), words),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'an answer that lands while the screen is going out keeps his words',
      build: build,
      act: (cubit) async {
        await startSaving(cubit);
        cubit.leaveKeepingDraft();
        reply.complete(saved('في القداس'));
        await save;
      },
      verify: (_) async => expect(await kept(), words),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'an old answer arriving late leaves the newer words',
      build: build,
      act: (cubit) async {
        await startSaving(cubit);
        await cubit.close();
        final back = build();
        addTearDown(back.close);
        await back.load();
        back.edit(const AnswerDraft(text: 'كلام أحدث'));
        reply.complete(saved('في القداس'));
        await save;
      },
      verify: (_) async =>
          expect(await kept(), const AnswerDraft(text: 'كلام أحدث')),
    );
  });
}
