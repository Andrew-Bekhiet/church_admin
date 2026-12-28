import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

/// Filled when the rule has its question, dashed when it does not.
class RuleQuestionCard extends StatelessWidget {
  static const double _edgeWidth = 4;

  final RuleEntry entry;
  final bool isReadOnly;
  final List<CoreCohort> knownCohorts;
  final bool showsAnswerReader;
  final VoidCallback? onTap;

  const RuleQuestionCard({
    required this.entry,
    required this.isReadOnly,
    this.knownCohorts = const [],
    this.showsAnswerReader = false,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final item = entry.item;
    final isInRule = entry.isInRule;
    final tags = [
      if (entry.daysInWords case final days?) RuleTag(label: days),
      for (final source in entry.sources(known: knownCohorts))
        RuleTag(label: source.label),
      if (item.question case final question? when showsAnswerReader)
        RuleTag(
          key: RuleQuestionCardKeys.answerReaderFor(item.key),
          label: question.visibility.followerLabel,
          isLocked: question.visibility == AnswerVisibility.private,
        ),
    ];

    return RuleTile(
      key: RuleQuestionCardKeys.selfFor(item.key),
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
                item.name,
                key: RuleQuestionCardKeys.textFor(item.key),
                style: TextTheme.of(context).bodyLarge,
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
