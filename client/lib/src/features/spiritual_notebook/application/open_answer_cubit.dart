import 'package:church_admin/src/core/providers.dart';
import 'package:church_admin/src/core/providers/spiritual_notebook_providers.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/open_answer_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/data/core_notebook_api.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/own_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_to_answer.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Reads the day of a saved answer, which alone says what can still be done
/// with it.
class OpenAnswerCubit extends Cubit<OpenAnswerState> {
  final String _profileId;
  final CoreNotebookApi _notebookApi;

  OpenAnswerCubit({required this._profileId, CoreNotebookApi? notebookApi})
    : _notebookApi =
          notebookApi ?? globalProviderContainer.read(coreNotebookApiProvider),
      super(const OpenAnswerIdle());

  /// Nothing while this one is being read or any is open. A second choice
  /// wins over the first.
  Future<void> readQuestionOf(OwnAnswer answer) async {
    final reading = OpenAnswerReading(answer);
    if (state is OpenAnswerReady || state == reading) return;
    emit(reading);
    OpenAnswerState next;
    try {
      final day = await _notebookApi.getDay(_profileId, answer.day);
      final item = day.items.firstWhereOrNull(
        (item) => item.key == answer.itemKey,
      );
      next = item == null || item.question == null && item.answer == null
          ? const OpenAnswerGone()
          : OpenAnswerReady(
              QuestionToAnswer.of(day, item),
            );
    } on CoreApiException catch (error) {
      next = OpenAnswerFailed(error);
    }
    if (!isClosed && state == reading) emit(next);
  }

  void forgetQuestion() => emit(const OpenAnswerIdle());
}
