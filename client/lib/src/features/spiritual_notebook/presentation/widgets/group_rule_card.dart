import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_version_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_tags.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_inline_progress.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class GroupRuleCard extends StatelessWidget {
  final GroupRule rule;

  /// Where the rule comes from when it is not the cohort's own; such a rule
  /// is read-only here.
  final String? inheritedInWords;
  final VoidCallback? onEdit;
  final VoidCallback? onEnd;
  final VoidCallback? onOpen;

  /// The rule is being ended: a spinner stands in its menu's place.
  final bool isEnding;

  const GroupRuleCard({
    required this.rule,
    this.isEnding = false,
    this.inheritedInWords,
    this.onEdit,
    this.onEnd,
    this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final secondaryStyle = textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final hasMenu = onEdit != null || onEnd != null;

    return Card.outlined(
      key: GroupRuleCardKeys.selfFor(rule.id),
      color: colorScheme.surfaceContainerLowest,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Semantics(
          button: onOpen == null ? null : true,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              top: 8,
              end: 4,
              bottom: 12,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        rule.titleIn(texts),
                        key: GroupRuleCardKeys.titleFor(rule.id),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isEnding)
                      SizedBox.square(
                        dimension: kMinInteractiveDimension,
                        child: Center(
                          child: ServantInlineProgress(
                            progressKey: GroupRuleCardKeys.endingProgressFor(
                              rule.id,
                            ),
                          ),
                        ),
                      )
                    else if (hasMenu)
                      PopupMenuButton<VoidCallback>(
                        key: GroupRuleCardKeys.menuFor(rule.id),
                        tooltip: texts.notebookRules.groupRuleCard.menu,
                        icon: const Icon(Symbols.more_vert),
                        onSelected: (action) => action(),
                        itemBuilder: (_) => [
                          if (onEdit case final edit?)
                            PopupMenuItem(
                              key: GroupRuleCardKeys.edit,
                              value: edit,
                              child: Text(texts.notebook.actions.edit),
                            ),
                          if (onEnd case final end?)
                            PopupMenuItem(
                              key: GroupRuleCardKeys.end,
                              value: end,
                              child: Text(
                                texts.notebookRules.groupRuleCard.end,
                              ),
                            ),
                        ],
                      )
                    else
                      const SizedBox(height: 48),
                    if (onOpen != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 12),
                        child: Icon(
                          Symbols.chevron_forward,
                          key: GroupRuleCardKeys.openFor(rule.id),
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                GroupRuleTags(rule: rule, inheritedInWords: inheritedInWords),
                Text(
                  rule.datesIn(texts),
                  key: GroupRuleCardKeys.datesFor(rule.id),
                  style: secondaryStyle,
                ),
                if (rule.nextIn(texts) case final next?)
                  Text(
                    next,
                    key: GroupRuleCardKeys.nextFor(rule.id),
                    style: secondaryStyle,
                  ),
                if (rule.setByName case final setBy?)
                  Text(
                    texts.notebookRules.groupRuleCard.setBy(name: setBy),
                    key: GroupRuleCardKeys.setByFor(rule.id),
                    style: secondaryStyle,
                  ),
                if (rule.current.countsIn(texts) case final counts?)
                  Text(
                    counts,
                    key: GroupRuleCardKeys.countsFor(rule.id),
                    style: textTheme.bodyMedium,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

abstract final class GroupRuleCardKeys extends WidgetKeys {
  static const Key edit = ValueKey((GroupRuleCardKeys, #edit));
  static const Key end = ValueKey((GroupRuleCardKeys, #end));

  static Key selfFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #selfFor, ruleId));
  static Key titleFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #titleFor, ruleId));
  static Key countsFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #countsFor, ruleId));
  static Key openFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #openFor, ruleId));
  static Key datesFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #datesFor, ruleId));
  static Key nextFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #nextFor, ruleId));
  static Key setByFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #setByFor, ruleId));
  static Key endingProgressFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #endingProgressFor, ruleId));
  static Key menuFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #menuFor, ruleId));
}
