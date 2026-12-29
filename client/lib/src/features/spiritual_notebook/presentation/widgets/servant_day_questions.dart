import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/day_question_card.dart';
import 'package:material_ui/material_ui.dart';

class ServantDayQuestions extends StatelessWidget {
  final List<DayItem> questions;

  /// What the notebook calls the day: «النهارده», «امبارح» …
  final String dayName;

  final ValueChanged<DayItem>? onOpen;

  /// Not on a closed day, where only a question with words waiting opens.
  final bool canWrite;

  /// The keys of the questions whose words wait on the phone.
  final Set<String> waiting;

  const ServantDayQuestions({
    required this.questions,
    required this.dayName,
    required this.onOpen,
    this.canWrite = true,
    this.waiting = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(
          texts.notebookAnswers.question.ofDay(day: dayName),
          key: ServantDayQuestionsKeys.title,
          style: TextTheme.of(context).titleMedium,
        ),
        for (final item in questions)
          DayQuestionCard(
            key: ServantDayQuestionsKeys.cardFor(item.key),
            question: switch (item.seenQuestion) {
              '' => item.nameIn(texts),
              final question => question,
            },
            visibility: item.seenVisibility,
            answerState: item.answerState,
            askedBy: item.cohortSourceBriefIn(texts),
            isWaiting: waiting.contains(item.key),
            onOpen: switch (onOpen) {
              final open? when canWrite || waiting.contains(item.key) =>
                () => open(item),
              _ => null,
            },
          ),
      ],
    );
  }
}

abstract final class ServantDayQuestionsKeys extends WidgetKeys {
  static const Key title = ValueKey((ServantDayQuestionsKeys, #title));

  static Key cardFor(String itemKey) =>
      ValueKey((ServantDayQuestionsKeys, #cardFor, itemKey));
}
