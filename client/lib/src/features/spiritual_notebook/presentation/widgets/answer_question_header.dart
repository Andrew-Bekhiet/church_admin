import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/application/answer_followers_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/answer_followers_in_words.dart';
import 'package:material_ui/material_ui.dart';

/// Above the field: what is asked, who reads the answer, and a saved answer
/// the words were not written over.
class AnswerQuestionHeader extends StatelessWidget {
  final String question;
  final String? askedBy;
  final AnswerVisibility visibility;
  final AnswerFollowersState followers;
  final DayAnswer? newerAnswer;
  final VoidCallback onRetryFollowers;

  const AnswerQuestionHeader({
    required this.question,
    required this.visibility,
    required this.followers,
    required this.onRetryFollowers,
    this.askedBy,
    this.newerAnswer,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final quietStyle = textTheme.bodyMedium?.copyWith(
      color: ColorScheme.of(context).onSurfaceVariant,
    );
    final canRetry =
        visibility == AnswerVisibility.shared &&
        followers is AnswerFollowersFailed;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          question,
          key: AnswerQuestionHeaderKeys.question,
          style: textTheme.headlineSmall,
        ),
        Text(
          [
            ?askedBy,
            followers.inWordsFor(visibility),
          ].join(texts.notebook.listSeparator),
          key: AnswerQuestionHeaderKeys.readers,
          style: quietStyle,
        ),
        if (canRetry)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: AnswerQuestionHeaderKeys.retryReaders,
              onPressed: onRetryFollowers,
              child: Text(
                texts.notebook.actions.retry,
                key: AnswerQuestionHeaderKeys.retryFollowersLabel,
              ),
            ),
          ),
        if (newerAnswer case final newer?)
          Semantics(
            liveRegion: true,
            child: Card.outlined(
              key: AnswerQuestionHeaderKeys.newerAnswer,
              margin: EdgeInsets.zero,
              color: ColorScheme.of(context).surfaceContainerLowest,
              child: Padding(
                padding: const EdgeInsetsDirectional.all(12),
                child: Text(
                  [
                    texts.notebookAnswers.answer.newerSaved,
                    newer.text,
                    ?newer.verse?.inWords,
                  ].join('\n'),
                  style: textTheme.bodyMedium,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

abstract final class AnswerQuestionHeaderKeys extends WidgetKeys {
  static const Key question = ValueKey((AnswerQuestionHeaderKeys, #question));
  static const Key readers = ValueKey((AnswerQuestionHeaderKeys, #readers));
  static const Key retryReaders = ValueKey(
    (AnswerQuestionHeaderKeys, #retryReaders),
  );
  static const Key retryFollowersLabel = ValueKey(
    (AnswerQuestionHeaderKeys, #retryFollowersLabel),
  );
  static const Key newerAnswer = ValueKey(
    (AnswerQuestionHeaderKeys, #newerAnswer),
  );
}
