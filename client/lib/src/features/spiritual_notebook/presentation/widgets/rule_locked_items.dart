import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/held_rule_entry_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_entry_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_verses_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_view_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_section_title.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:material_ui/material_ui.dart';

class RuleLockedItems extends StatelessWidget {
  final RuleView rule;

  /// They say whether the rule an item is from, or that raised it, is a
  /// class's or a service's.
  final List<CoreCohort> knownCohorts;

  final CairoDay? today;

  final bool _isOwn;

  String get title => _isOwn
      ? t.notebookRules.source(source: RuleSource.own)
      : rule.groupItemsTitleIn(t, known: knownCohorts);

  List<HeldRuleEntry> get entries =>
      _isOwn ? rule.ownEntries : rule.groupEntries;

  bool get _namesSources =>
      !_isOwn && rule.groupTagsDifferIn(t, known: knownCohorts);

  String get _whyLocked => _isOwn
      ? t.notebookRules.ownItems.addedByHimself
      : t.notebookRules.memberRule.groupItemsNote;

  const RuleLockedItems({
    required this.rule,
    required this.knownCohorts,
    this.today,
    super.key,
  }) : _isOwn = false;

  const RuleLockedItems.own({
    required this.rule,
    required this.knownCohorts,
    this.today,
    super.key,
  }) : _isOwn = true;

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    final mutedColor = ColorScheme.of(context).onSurfaceVariant;
    final namesSources = _namesSources;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        RuleSectionTitle(
          title: title,
          trailing: Text(
            texts.notebookRules.item.lockedHere,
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
                label: entry.item.nameInRuleIn(texts),
              ),
              if (entry.readingIn(texts) case final reading?)
                RuleTag(
                  key: RuleLockedItemsKeys.readingFor(entry.item.key),
                  label: reading,
                ),
              if (entry.item.verses?.detailFrom(today ?? CairoDay.today())
                  case final verses?)
                RuleTag(
                  key: RuleLockedItemsKeys.versesFor(entry.item.key),
                  label: verses,
                ),
              for (final (index, target) in entry.targetsIn(texts).indexed)
                RuleTag(
                  key: RuleLockedItemsKeys.targetFor(entry.item.key, index),
                  label: target,
                ),
              if (entry.daysBesideTargetsIn(texts) case final days?)
                RuleTag(
                  key: RuleLockedItemsKeys.daysFor(entry.item.key),
                  label: days,
                ),
              for (final (index, source)
                  in entry.sourcesIn(texts, known: knownCohorts).indexed)
                if (namesSources || source.namesDays)
                  RuleTag(
                    key: RuleLockedItemsKeys.sourceFor(entry.item.key, index),
                    label: source.label,
                  ),
              for (final (index, raise)
                  in entry.raisesIn(texts, known: knownCohorts).indexed)
                RuleTag(
                  key: RuleLockedItemsKeys.raisedFor(entry.item.key, index),
                  label: raise,
                ),
            ],
          ),
        Text(
          _whyLocked,
          key: RuleLockedItemsKeys.whyLocked,
          style: TextTheme.of(
            context,
          ).bodySmall?.copyWith(color: mutedColor),
        ),
      ],
    );
  }
}

abstract final class RuleLockedItemsKeys extends WidgetKeys {
  static const Key whyLocked = ValueKey(
    (RuleLockedItemsKeys, #whyLocked),
  );

  static Key itemFor(String itemKey) =>
      ValueKey((RuleLockedItemsKeys, #itemFor, itemKey));
  static Key nameFor(String itemKey) =>
      ValueKey((RuleLockedItemsKeys, #nameFor, itemKey));
  static Key readingFor(String itemKey) =>
      ValueKey((RuleLockedItemsKeys, #readingFor, itemKey));
  static Key versesFor(String itemKey) =>
      ValueKey((RuleLockedItemsKeys, #versesFor, itemKey));
  static Key targetFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleLockedItemsKeys, #targetFor, itemKey, index));
  static Key daysFor(String itemKey) =>
      ValueKey((RuleLockedItemsKeys, #daysFor, itemKey));
  static Key sourceFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleLockedItemsKeys, #sourceFor, itemKey, index));
  static Key raisedFor(String itemKey, [int index = 0]) =>
      ValueKey((RuleLockedItemsKeys, #raisedFor, itemKey, index));
}
