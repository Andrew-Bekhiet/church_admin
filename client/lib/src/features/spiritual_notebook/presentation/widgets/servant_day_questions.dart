import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class ServantDayQuestions extends StatelessWidget {
  final List<DayItem> questions;

  /// What the notebook calls the day: «النهارده», «امبارح» …
  final String dayName;

  /// None on a closed day.
  final ValueChanged<DayItem>? onOpen;

  const ServantDayQuestions({
    required this.questions,
    required this.dayName,
    required this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 10,
    children: [
      Text('سؤال $dayName', style: TextTheme.of(context).titleMedium),
      for (final item in questions)
        DayQuestionCard(
          key: ServantDayQuestionsKeys.cardFor(item.key),
          question: switch (item.seenQuestion) {
            '' => item.name,
            final question => question,
          },
          visibility: item.seenVisibility,
          answerState: item.answerState,
          askedBy: item.cohortSourceBrief,
          onOpen: switch (onOpen) {
            final open? => () => open(item),
            null => null,
          },
        ),
    ],
  );
}

abstract final class ServantDayQuestionsKeys extends WidgetKeys {
  static Key cardFor(String itemKey) =>
      ValueKey((ServantDayQuestionsKeys, #cardFor, itemKey));
}
