import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/answer_visibility.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/theme/spiritual_notebook_colors.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/answer_visibility_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_entry_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_question_list.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tile.dart';
import 'package:material_ui/material_ui.dart';

/// Filled when the rule has its question, dashed when it does not.
class RuleQuestionCard extends StatelessWidget {
  static const double _edgeWidth = 4;

  final RuleEntry entry;
  final bool isReadOnly;
  final List<CoreCohort> knownCohorts;
  final bool showsAnswerReader;
  final bool isReadersOwn;
  final String? removedLabel;
  final VoidCallback? onTap;

  const RuleQuestionCard({
    required this.entry,
    required this.isReadOnly,
    this.knownCohorts = const [],
    this.showsAnswerReader = false,
    this.isReadersOwn = false,
    this.removedLabel,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    final entry = this.entry;
    final item = entry.item;
    final itemKey = item.key;
    final isInRule = entry.isInRule;
    final bodyStyle = TextTheme.of(context).bodyLarge;
    final tags = [
      if (entry.daysIn(texts) case final days?)
        RuleTag(
          key: RuleQuestionListKeys.daysFor(itemKey),
          label: days,
        ),
      for (final source in entry.sourcesIn(
        texts,
        known: knownCohorts,
        toItsWriter: isReadersOwn,
      ))
        RuleTag(label: source.label),
      if (item.question case final question? when isInRule && showsAnswerReader)
        RuleTag(
          key: RuleQuestionCardKeys.answerReaderFor(itemKey),
          label: question.visibility.followerLabelIn(texts),
          isLocked: question.visibility == AnswerVisibility.private,
        ),
      if (entry.isRemoved)
        RuleTag(
          key: RuleQuestionListKeys.removedFor(itemKey),
          label: removedLabel ?? texts.notebookRules.item.removed,
        ),
    ];

    return RuleTile(
      key: RuleQuestionCardKeys.selfFor(itemKey),
      isInRule: isInRule,
      isReadOnly: isReadOnly,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: isInRule
              ? BorderDirectional(
                  start: BorderSide(
                    color: SpiritualNotebookColors.of(context).accent,
                    width: _edgeWidth,
                  ),
                )
              : null,
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 16,
            top: 12,
            end: 12,
            bottom: 12,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text(
                item.nameIn(texts),
                key: RuleQuestionCardKeys.textFor(itemKey),
                style: entry.isRemoved
                    ? bodyStyle?.copyWith(
                        color: ColorScheme.of(context).onSurfaceVariant,
                      )
                    : bodyStyle,
              ),
              if (tags.isNotEmpty)
                Wrap(spacing: 6, runSpacing: 6, children: tags),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class RuleQuestionCardKeys extends WidgetKeys {
  static Key answerReaderFor(String itemKey) =>
      ValueKey((RuleQuestionCardKeys, #answerReaderFor, itemKey));
  static Key selfFor(String itemKey) =>
      ValueKey((RuleQuestionCardKeys, #selfFor, itemKey));
  static Key textFor(String itemKey) =>
      ValueKey((RuleQuestionCardKeys, #textFor, itemKey));
}
