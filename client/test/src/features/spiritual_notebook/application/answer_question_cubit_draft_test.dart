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
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_verse.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/seen_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/stored_answer_draft.dart';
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

  const stored = StoredAnswerDraft(
    draft: words,
    seen: SeenQuestion(text: asked, visibility: AnswerVisibility.shared),
  );

  late FakeCoreServer server;
  late AnswerDraftStore drafts;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    server = FakeCoreServer();
    drafts = AnswerDraftStore(loggingService: LoggingService.I);
  });

  AnswerQuestionCubit build({
    DayAnswer? answer,
    bool isEditable = true,
    AnswerDraftStore? store,
  }) => AnswerQuestionCubit(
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
    drafts: store ?? drafts,
  );

  const offline = FakeCoreReply.offline();

  Future<AnswerDraft?> kept() async => (await drafts.read(id))?.draft;

  group('AnswerQuestionCubit words on the phone', () {
    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'are there the moment they are typed',
      build: build,
      act: (cubit) async {
        await cubit.load();
        cubit.edit(words);
        await pumpEventQueue();
      },
      verify: (_) async => expect(
        await AnswerDraftStore(loggingService: LoggingService.I).read(id),
        isNotNull,
      ),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'with a verse of another shape read as none, and he can write',
      setUp: () async {
        await drafts.write(
          id,
          const StoredAnswerDraft(
            draft: AnswerDraft(
              text: 'في القداس',
              verse: AnswerVerse(
                book: 'JHN',
                bookName: 'يوحنا',
                chapter: 3,
                verse: 16,
              ),
            ),
            seen: SeenQuestion(
              text: asked,
              visibility: AnswerVisibility.shared,
            ),
          ),
        );
        final preferences = await SharedPreferences.getInstance();
        final key = preferences.getKeys().single;
        await preferences.setString(
          key,
          preferences
              .getString(key)!
              .replaceFirst('"chapter":3', '"chapter":"3"'),
        );
      },
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state, isA<AnswerQuestionEditing>());
        expect(cubit.state.page.draft, AnswerDraft.empty);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'come back when he does',
      setUp: () => drafts.write(id, stored),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.page.draft, words);
        expect(cubit.state.page.newerAnswer, isNull);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'older than an answer saved elsewhere are shown beside it',
      setUp: () => drafts.write(id, stored),
      build: () => build(
        answer: const DayAnswer(
          text: 'من الموبايل التاني',
          visibility: AnswerVisibility.shared,
        ),
      ),
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.page.draft, words);
        expect(cubit.state.page.newerAnswer?.text, 'من الموبايل التاني');
      },
    );

    const onPhone = DayAnswer(
      text: 'المحفوظ',
      visibility: AnswerVisibility.shared,
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'are not kept for a saved answer he only cleared',
      build: () => build(answer: onPhone),
      act: (cubit) async {
        await cubit.load();
        cubit.edit(AnswerDraft.empty);
        await pumpEventQueue();
      },
      verify: (_) async => expect(await kept(), isNull),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'of a day that closed are there to copy, and nothing is sent',
      setUp: () => drafts.write(id, stored),
      build: () => build(isEditable: false),
      act: (cubit) async {
        await cubit.load();
        cubit.edit(const AnswerDraft(text: 'تاني'));
        await cubit.save();
      },
      verify: (cubit) {
        expect(cubit.state, isA<AnswerQuestionDayClosed>());
        expect(cubit.state.page.draft, words);
        expect(server.requestsTo(answerPath), isEmpty);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'of a closed day go when he leaves them knowing they are lost',
      setUp: () => drafts.write(id, stored),
      build: () => build(isEditable: false),
      act: (cubit) async {
        await cubit.load();
        await cubit.leaveDroppingDraft();
      },
      verify: (_) async => expect(await kept(), isNull),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'stay when he leaves them to come back to',
      setUp: () => drafts.write(id, stored),
      build: build,
      act: (cubit) async {
        await cubit.load();
        cubit.leaveKeepingDraft();
      },
      verify: (_) async => expect(await kept(), words),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'stay when the screen of a closed day closes by itself',
      setUp: () => drafts.write(id, stored),
      build: () => build(isEditable: false),
      act: (cubit) => cubit.load(),
      verify: (_) async => expect(await kept(), words),
    );

    const private = SeenQuestion(
      text: asked,
      visibility: AnswerVisibility.private,
    );
    const otherText = SeenQuestion(
      text: 'سؤال تاني؟',
      visibility: AnswerVisibility.shared,
    );

    for (final (name, seen, isTold) in [
      ('who reads it changed', private, true),
      ('the question changed', otherText, true),
      ('nothing changed', stored.seen, false),
    ]) {
      blocTest<AnswerQuestionCubit, AnswerQuestionState>(
        'come back ${isTold ? 'with' : 'without'} a warning when $name',
        setUp: () => drafts.write(
          id,
          StoredAnswerDraft(draft: words, seen: seen),
        ),
        build: build,
        act: (cubit) => cubit.load(),
        verify: (cubit) {
          expect(
            cubit.state,
            isTold
                ? isA<AnswerQuestionChanged>()
                : isA<AnswerQuestionRestored>(),
          );
          expect(cubit.state.page.draft, words);
        },
      );
    }

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'still warn after he typed on and left without saving',
      setUp: () => drafts.write(
        id,
        const StoredAnswerDraft(draft: words, seen: private),
      ),
      build: build,
      act: (cubit) async {
        await cubit.load();
        cubit.edit(const AnswerDraft(text: 'وبعده'));
      },
      verify: (_) async => expect((await drafts.read(id))?.seen, private),
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'warn no more once he pressed save knowing it',
      setUp: () async {
        server.reply(answerPath, [offline]);
        await drafts.write(
          id,
          const StoredAnswerDraft(draft: words, seen: private),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.save();
        cubit.edit(const AnswerDraft(text: 'وبعده'));
      },
      verify: (_) async => expect((await drafts.read(id))?.seen, stored.seen),
    );

    late Completer<void> answered;

    AnswerQuestionCubit buildOverSlowPhone({DayAnswer? answer}) {
      answered = Completer<void>();

      return build(
        answer: answer,
        store: AnswerDraftStore(
          getPreferences: () async {
            await answered.future;

            return SharedPreferences.getInstance();
          },
          loggingService: LoggingService.I,
        ),
      );
    }

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'are not sent over before the phone has given them back',
      setUp: () => drafts.write(id, stored),
      build: () => buildOverSlowPhone(answer: onPhone),
      act: (cubit) async {
        final loading = cubit.load();
        final saving = cubit.save();
        answered.complete();
        await (loading, saving).wait;
      },
      verify: (cubit) {
        expect(server.requestsTo(answerPath), isEmpty);
        expect(cubit.state.page.draft, words);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'are not written over by what is typed before the phone gives them back',
      setUp: () => drafts.write(id, stored),
      build: buildOverSlowPhone,
      act: (cubit) async {
        final loading = cubit.load();
        cubit.edit(const AnswerDraft(text: 'ف'));
        answered.complete();
        await loading;
        await pumpEventQueue();
      },
      verify: (cubit) async {
        expect(cubit.state, isA<AnswerQuestionRestored>());
        expect(cubit.state.page.draft, words);
        expect(await kept(), words);
      },
    );

    blocTest<AnswerQuestionCubit, AnswerQuestionState>(
      'leave the screen open for writing when there are none',
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [isA<AnswerQuestionEditing>()],
    );
  });
}
