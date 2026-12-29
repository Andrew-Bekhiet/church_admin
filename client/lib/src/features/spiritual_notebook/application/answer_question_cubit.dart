import 'dart:async';

import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_page.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_question_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/core_write_runner.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/answer_draft_store.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_questions_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_draft_id.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

/// Writes or edits the servant's answer to one question of one day.
class AnswerQuestionCubit extends Cubit<AnswerQuestionState>
    with CoreWriteRunner<AnswerQuestionState> {
  @override
  final Uuid uuid;

  final String _profileId;
  final CoreQuestionsApi _questionsApi;
  final CoreNotebookApi _notebookApi;
  final AnswerDraftStore _drafts;

  bool _hasLeft = false;

  AnswerDraftId get _draftId => AnswerDraftId(
    profileId: _profileId,
    day: state.page.question.day,
    itemKey: state.page.question.itemKey,
  );

  AnswerQuestionCubit({
    required this._profileId,
    required QuestionToAnswer question,
    this.uuid = const Uuid(),
    CoreQuestionsApi? questionsApi,
    CoreNotebookApi? notebookApi,
    AnswerDraftStore? drafts,
  }) : _questionsApi =
           questionsApi ??
           globalProviderContainer.read(coreQuestionsApiProvider),
       _notebookApi =
           notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
       _drafts =
           drafts ?? globalProviderContainer.read(answerDraftStoreProvider),
       super(AnswerQuestionRestoring(AnswerQuestionPage.opening(question)));

  /// Takes back the words the phone kept; nothing can be written before.
  Future<void> load() async {
    if (state is! AnswerQuestionRestoring) return;
    final id = _draftId;
    final stored = await _drafts.read(id);
    if (isClosed) return;
    if (stored == null) return emit(state.page.opened());
    if (!stored.draft.isHeldAs(state.page.question.answer)) {
      return emit(state.page.restored(stored));
    }
    emit(state.page.opened());
    await _drafts.remove(id);
  }

  /// Keeps [draft] on the phone as it is written; nothing changes while it
  /// cannot be sent.
  void edit(AnswerDraft draft) {
    if (!state.isOpen || draft == state.page.draft) return;
    final page = state.page.copyWith(draft: draft);
    emit(AnswerQuestionEditing(page));
    unawaited(
      draft.isWorthKeepingOver(page.question.answer)
          ? _drafts.write(_draftId, page.stored)
          : _drafts.remove(_draftId),
    );
  }

  Future<void> save() async {
    if (!state.isOpen) return;
    final sent = state.page.draft;
    if (!sent.isValid) return emit(AnswerQuestionInvalid(state.page));
    final question = state.page.question;
    final id = _draftId;
    emit(AnswerQuestionSaving(state.page.copyWith(seen: question.seen)));
    CoreApiException? refusal;
    await runCoreWrite(
      action: (#writeAnswer, question.day, question.itemKey),
      content: (sent, question.seen),
      write: (opId) async {
        final day = await _questionsApi.writeAnswer(
          profileId: _profileId,
          day: question.day,
          itemKey: question.itemKey,
          opId: opId,
          draft: sent,
          seen: question.seen,
        );
        // Left: the notebook may show the day from before this write, so the
        // words stay until a day shows them. He has left once he chose to,
        // while the screen is still going out.
        if (!_hasLeft &&
            !isClosed &&
            sent.isHeldAs(state.page.itemIn(day)?.answer)) {
          await _drafts.removeIfHolds(id, sent);
        }

        return day;
      },
      onSuccess: (day) => state.page.afterSaving(day),
      onFailure: (error) {
        // Both may mean the day is no longer what he saw: it is read first.
        if (error is CoreConflictException ||
            error is CoreValidationException) {
          refusal = error;

          return null;
        }

        return AnswerQuestionSaveFailed(state.page, error);
      },
    );
    if (refusal case final refused? when !isClosed) await _readAgain(refused);
  }

  // After a refusal: the day says what changed. The words stay.
  Future<void> _readAgain(CoreApiException refusal) async {
    AnswerQuestionState next;
    try {
      final day = await _notebookApi.getDay(
        _profileId,
        state.page.question.day,
      );
      next = state.page.afterRefusal(day, refusal);
    } on CoreApiException catch (error) {
      next = AnswerQuestionSaveFailed(
        state.page,
        refusal is CoreValidationException ? refusal : error,
      );
    }
    if (!isClosed) emit(next);
  }

  /// He chose to leave words the phone goes on keeping.
  void leaveKeepingDraft() => _hasLeft = true;

  /// He chose to leave words he was told he cannot find again.
  Future<void> leaveDroppingDraft() {
    _hasLeft = true;

    return _drafts.remove(_draftId);
  }
}
