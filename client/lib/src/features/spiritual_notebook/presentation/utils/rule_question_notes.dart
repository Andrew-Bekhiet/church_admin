import 'package:church_admin/church_admin.dart';

extension RuleQuestionNotes on RuleQuestion {
  /// What stays of the answers already written under [before] once this is
  /// asked from [from]: each keeps its words and its reader. None when
  /// neither changes.
  String? noteOnAnswersOf(
    RuleQuestion before, {
    required CairoDay from,
    required CairoDay today,
  }) {
    final since = from.inWordsFrom(today);
    final notes = [
      switch ((before.visibility, visibility)) {
        (AnswerVisibility.shared, AnswerVisibility.private) =>
          'الإجابات اللي اتكتبت وهي «بتوصل» هتفضل توصلك. '
              'ومن $since الإجابات الجديدة هتبقى خاصة.',
        (AnswerVisibility.private, AnswerVisibility.shared) =>
          'الإجابات اللي اتكتبت وهي «خاصة» هتفضل خاصة. '
              'ومن $since الإجابات الجديدة هتوصلك.',
        _ => null,
      },
      if (before.text.asCoreKeeps != text.asCoreKeeps)
        'الإجابات اللي اتكتبت هتفضل على السؤال القديم.',
    ].nonNulls;

    return notes.isEmpty ? null : notes.join(' ');
  }
}
