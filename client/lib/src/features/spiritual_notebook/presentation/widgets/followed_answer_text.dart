import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/followed_answer.dart';
import 'package:material_ui/material_ui.dart';

/// One answer as somebody who follows its writer reads it.
class FollowedAnswerText extends StatelessWidget {
  final FollowedAnswer answer;

  /// The question this answer stands under on the screen.
  final String questionShown;

  /// Whether the line above already says he answered.
  final bool isUnderAnswered;

  const FollowedAnswerText({
    required this.answer,
    required this.questionShown,
    this.isUnderAnswered = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).notebookAnswers;
    final textTheme = TextTheme.of(context);
    final questionThen = answer.questionText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        if (questionThen.isNotEmpty && questionThen != questionShown)
          Text(
            texts.person.questionThen(question: questionThen),
            key: FollowedAnswerTextKeys.questionThen,
            style: textTheme.labelMedium,
          ),
        if (answer.verse case final verse?)
          Text(
            verse.inWords,
            key: FollowedAnswerTextKeys.verse,
            style: textTheme.labelLarge,
          ),
        if (answer.text case final text?)
          Text(text, key: FollowedAnswerTextKeys.words)
        else if (answer.verse == null)
          Text(
            isUnderAnswered
                ? texts.person.wordsWithheld
                : texts.person.answeredWordsWithheld,
            key: FollowedAnswerTextKeys.words,
          ),
      ],
    );
  }
}

abstract final class FollowedAnswerTextKeys extends WidgetKeys {
  static const Key questionThen = ValueKey(
    (FollowedAnswerTextKeys, #questionThen),
  );
  static const Key verse = ValueKey((FollowedAnswerTextKeys, #verse));
  static const Key words = ValueKey((FollowedAnswerTextKeys, #words));
}
