import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_followers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/followers_in_words.dart';

extension AnswerFollowersInWords on AnswerFollowersState {
  /// What the writer is told about who reads an answer of [visibility].
  String inWordsFor(AnswerVisibility visibility) => switch ((
    visibility,
    this,
  )) {
    (AnswerVisibility.private, _) => t.notebookAnswers.readers.nobodyElse(
      visibility: t.notebookAnswers.visibility(visibility: visibility),
    ),

    (_, AnswerFollowersLoading()) => t.notebookAnswers.readers.loading(
      visibility: t.notebookAnswers.visibility(visibility: visibility),
    ),

    (_, AnswerFollowersFailed()) => t.notebookAnswers.readers.loadFailed(
      visibility: t.notebookAnswers.visibility(visibility: visibility),
    ),

    (_, AnswerFollowersLoaded(:final followers)) => [
      t.notebookAnswers.visibility(visibility: visibility),
      followers.readersInWords ?? t.notebookAnswers.readers.nobodyFollows,
    ].join(t.notebook.listSeparator),
  };
}
