import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/question_error.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/standing_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/question_error_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/weekday_chips.dart';
import 'package:material_ui/material_ui.dart';

/// One of the Core's own questions with its switch; on, its days, how it is
/// answered, who reads it and whether it counts.
class StandingQuestionCard extends StatelessWidget {
  final StandingQuestion question;

  /// The question as the rule asks it; none while it is off.
  final RuleItemByDay? held;

  /// Why it is shown on and not switched here.
  final String? lockedInWords;

  /// Left on with no day picked.
  final bool isWithoutDays;

  final String? note;

  final ValueChanged<bool> onSwitched;
  final ValueChanged<Set<CoreWeekday>> onDaysChosen;
  final ValueChanged<RuleQuestion> onQuestionChanged;

  const StandingQuestionCard({
    required this.question,
    required this.held,
    required this.onSwitched,
    required this.onDaysChosen,
    required this.onQuestionChanged,
    this.isWithoutDays = false,
    this.lockedInWords,
    this.note,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final asked = lockedInWords == null ? held?.onFirstDay.question : null;
    final days = isWithoutDays
        ? const <CoreWeekday>{}
        : held?.days ?? WeekdaySet.everyDay.days;

    return Card.outlined(
      margin: EdgeInsets.zero,
      color: ColorScheme.of(context).surfaceContainerLowest,
      child: Padding(
        padding: const EdgeInsetsDirectional.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            SwitchListTile(
              key: StandingQuestionCardKeys.toggleFor(question.key),
              contentPadding: EdgeInsets.zero,
              title: Text(question.text),
              subtitle: switch (lockedInWords) {
                final words? => Text(
                  words,
                  key: StandingQuestionCardKeys.lockedNoteFor(question.key),
                ),
                null => null,
              },
              value: lockedInWords != null || held != null,
              onChanged: lockedInWords != null ? null : onSwitched,
            ),
            if (asked != null) ...[
              WeekdayChips(
                days: days,
                error: isWithoutDays
                    ? QuestionError.noDay.messageIn(texts)
                    : null,
                onChanged: onDaysChosen,
              ),
              Text(
                texts.notebookAnswers.question.answerAs(
                  kind: texts.notebookAnswers.kind(kind: question.answerKind),
                ),
              ),
              SwitchListTile(
                key: StandingQuestionCardKeys.visibilityFor(question.key),
                contentPadding: EdgeInsets.zero,
                title: Text(texts.notebookAnswers.question.reachesServants),
                subtitle: Text(
                  texts.notebookAnswers.visibilityChoice(
                    visibility: asked.visibility,
                  ),
                ),
                value: asked.visibility == AnswerVisibility.shared,
                onChanged: (isShared) => onQuestionChanged(
                  asked.copyWith(
                    visibility: isShared
                        ? AnswerVisibility.shared
                        : AnswerVisibility.private,
                  ),
                ),
              ),
              if (note case final note?)
                Text(
                  note,
                  key: StandingQuestionCardKeys.oldAnswersFor(question.key),
                  style: TextTheme.of(context).bodyMedium?.copyWith(
                    color: ColorScheme.of(context).onSurfaceVariant,
                  ),
                ),
              SwitchListTile(
                key: StandingQuestionCardKeys.countsFor(question.key),
                contentPadding: EdgeInsets.zero,
                title: Text(texts.notebookAnswers.question.countsInPoints),
                value: asked.countsInPoints,
                onChanged: (counts) => onQuestionChanged(
                  asked.copyWith(countsInPoints: counts),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

abstract final class StandingQuestionCardKeys extends WidgetKeys {
  static Key lockedNoteFor(String key) =>
      ValueKey((StandingQuestionCardKeys, #lockedNoteFor, key));
  static Key oldAnswersFor(String key) =>
      ValueKey((StandingQuestionCardKeys, #oldAnswersFor, key));
  static Key selfFor(String key) =>
      ValueKey((StandingQuestionCardKeys, #selfFor, key));
  static Key toggleFor(String key) =>
      ValueKey((StandingQuestionCardKeys, #toggleFor, key));
  static Key visibilityFor(String key) =>
      ValueKey((StandingQuestionCardKeys, #visibilityFor, key));
  static Key countsFor(String key) =>
      ValueKey((StandingQuestionCardKeys, #countsFor, key));
}
