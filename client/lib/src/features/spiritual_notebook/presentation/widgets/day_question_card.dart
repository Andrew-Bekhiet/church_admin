import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_answer_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// A question as the one who answers it sees it.
class DayQuestionCard extends StatelessWidget {
  final String question;
  final AnswerVisibility visibility;
  final String? askedBy;
  final DayAnswerState answerState;

  /// Whether words written for it wait on the phone, not saved.
  final bool isWaiting;

  /// None where nothing can be opened: a preview, a closed day with nothing
  /// waiting.
  final VoidCallback? onOpen;

  const DayQuestionCard({
    required this.question,
    required this.visibility,
    this.answerState = const Unanswered(),
    this.isWaiting = false,
    this.askedBy,
    this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final textTheme = TextTheme.of(context);
    final colorScheme = ColorScheme.of(context);
    final colors = SpiritualNotebookColors.of(context);
    final quietStyle = textTheme.bodySmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    // Nothing to open, and never called private.
    final isWithheld = answerState is AnswerWithheld;

    return Card.outlined(
      margin: EdgeInsets.zero,
      color: colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isWithheld ? null : onOpen,
        child: Padding(
          padding: const EdgeInsetsDirectional.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Text(
                question,
                key: DayQuestionCardKeys.question,
                style: textTheme.titleMedium,
              ),
              if (!isWithheld || askedBy != null)
                Row(
                  spacing: 6,
                  children: [
                    if (!isWithheld)
                      Icon(
                        switch (visibility) {
                          AnswerVisibility.private => Symbols.lock,
                          AnswerVisibility.shared => Symbols.visibility,
                        },
                        size: 16,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    Expanded(
                      child: Text(
                        [
                          ?askedBy,
                          if (!isWithheld)
                            texts.notebookAnswers.visibility(
                              visibility: visibility,
                            ),
                        ].join(texts.notebook.listSeparator),
                        key: DayQuestionCardKeys.visibility,
                        style: quietStyle,
                      ),
                    ),
                  ],
                ),
              ...switch (answerState) {
                Answered(:final answer) => [
                  Text(
                    answer.text,
                    key: DayQuestionCardKeys.answer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyMedium,
                  ),
                  if (answer.verse case final verse?)
                    Text(
                      verse.inWords,
                      key: DayQuestionCardKeys.verse,
                      style: quietStyle,
                    ),
                ],
                AnswerWithheld() => [
                  Text(
                    texts.notebookAnswers.answer.withheld,
                    key: DayQuestionCardKeys.withheld,
                    style: quietStyle,
                  ),
                ],
                Unanswered() => const <Widget>[],
              },
              if (isWaiting && !isWithheld)
                Text(
                  texts.notebookAnswers.answer.unsavedWords,
                  key: DayQuestionCardKeys.waiting,
                  style: quietStyle,
                ),
              if (onOpen case final open?
                  when !isWithheld && (isWaiting || answerState is Unanswered))
                FilledButton(
                  key: DayQuestionCardKeys.open,
                  style: FilledButton.styleFrom(
                    backgroundColor: colors.warning,
                    foregroundColor: colors.onWarning,
                  ),
                  onPressed: open,
                  child: Text(
                    isWaiting
                        ? texts.notebookAnswers.answer.openWritten
                        : texts.notebookAnswers.answer.write,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class DayQuestionCardKeys extends WidgetKeys {
  static const Key question = ValueKey((DayQuestionCardKeys, #question));
  static const Key visibility = ValueKey((DayQuestionCardKeys, #visibility));
  static const Key answer = ValueKey((DayQuestionCardKeys, #answer));
  static const Key verse = ValueKey((DayQuestionCardKeys, #verse));
  static const Key withheld = ValueKey((DayQuestionCardKeys, #withheld));
  static const Key open = ValueKey((DayQuestionCardKeys, #open));
  static const Key waiting = ValueKey((DayQuestionCardKeys, #waiting));
}
