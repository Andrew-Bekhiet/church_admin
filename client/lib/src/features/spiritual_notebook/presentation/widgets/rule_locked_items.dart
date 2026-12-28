import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class RuleLockedItems extends StatelessWidget {
  final RuleView rule;

  /// They say whether the rule an item is from, or that raised it, is a
  /// class's or a service's.
  final List<CoreCohort> knownCohorts;

  String get title => rule.groupItemsTitle(known: knownCohorts);

  List<HeldRuleEntry> get entries => rule.groupEntries;

  const RuleLockedItems({
    required this.rule,
    required this.knownCohorts,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final mutedColor = ColorScheme.of(context).onSurfaceVariant;
    final namesSources = rule.groupTagsDiffer(known: knownCohorts);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        RuleSectionTitle(
          title: title,
          trailing: Text(
            'مقفول هنا',
            style: TextTheme.of(
              context,
            ).labelMedium?.copyWith(color: mutedColor),
          ),
        ),
        for (final entry in entries)
          Wrap(
            key: RuleLockedItemsKeys.itemFor(entry.item.key),
            spacing: 6,
            runSpacing: 4,
            children: [
              RuleTag(
                key: RuleLockedItemsKeys.nameFor(entry.item.key),
                isLocked: true,
                label: entry.item.name,
              ),
              if (entry.readingInWords case final reading?)
                RuleTag(
                  key: RuleLockedItemsKeys.readingFor(entry.item.key),
                  label: reading,
                ),
              for (final (index, target) in entry.targetsInWords.indexed)
                RuleTag(
                  key: RuleLockedItemsKeys.targetFor(entry.item.key, index),
                  label: target,
                ),
              if (entry.daysBesideTargetsInWords case final days?)
                RuleTag(
                  key: RuleLockedItemsKeys.daysFor(entry.item.key),
                  label: days,
                ),
              for (final (index, source)
                  in entry.sources(known: knownCohorts).indexed)
                if (namesSources || source.namesDays)
                  RuleTag(
                    key: RuleLockedItemsKeys.sourceFor(entry.item.key, index),
                    label: source.label,
                  ),
              for (final (index, raise)
                  in entry.raisesInWords(known: knownCohorts).indexed)
                RuleTag(
                  key: RuleLockedItemsKeys.raisedFor(entry.item.key, index),
                  label: raise,
                ),
            ],
          ),
        Text(
          'بتتغير من قانون الفصل أو الخدمة، مش من هنا.',
          key: RuleLockedItemsKeys.whereToChange,
          style: TextTheme.of(
            context,
          ).bodySmall?.copyWith(color: mutedColor),
        ),
      ],
    );
  }
}

abstract final class RuleLockedItemsKeys extends WidgetKeys {
  static const Key whereToChange = ValueKey(
    (RuleLockedItemsKeys, #whereToChange),
  );

  static Key itemFor(String itemKey) =>
      ValueKey((RuleLockedItemsKeys, #itemFor, itemKey));
  static Key nameFor(String itemKey) =>
      ValueKey((RuleLockedItemsKeys, #nameFor, itemKey));
  static Key readingFor(String itemKey) =>
      ValueKey((RuleLockedItemsKeys, #readingFor, itemKey));
  static Key targetFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleLockedItemsKeys, #targetFor, itemKey, index));
  static Key daysFor(String itemKey) =>
      ValueKey((RuleLockedItemsKeys, #daysFor, itemKey));
  static Key sourceFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleLockedItemsKeys, #sourceFor, itemKey, index));
  static Key raisedFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleLockedItemsKeys, #raisedFor, itemKey, index));
}
