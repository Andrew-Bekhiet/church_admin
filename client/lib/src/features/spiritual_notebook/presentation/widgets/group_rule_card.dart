import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class GroupRuleCard extends StatelessWidget {
  static const String _serviceWord = 'خدمة';

  final GroupRule rule;

  /// The service the rule comes from when it is not the cohort's own; such
  /// a rule is read-only here.
  final String? inheritedFrom;
  final VoidCallback? onEdit;
  final VoidCallback? onEnd;
  final VoidCallback? onOpen;

  const GroupRuleCard({
    required this.rule,
    this.inheritedFrom,
    this.onEdit,
    this.onEnd,
    this.onOpen,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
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
                        rule.title,
                        key: GroupRuleCardKeys.titleFor(rule.id),
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (hasMenu)
                      PopupMenuButton<VoidCallback>(
                        key: GroupRuleCardKeys.menuFor(rule.id),
                        tooltip: 'خيارات القانون',
                        icon: const Icon(Symbols.more_vert),
                        onSelected: (action) => action(),
                        itemBuilder: (context) => [
                          if (onEdit case final edit?)
                            PopupMenuItem(
                              key: GroupRuleCardKeys.edit,
                              value: edit,
                              child: const Text('تعديل'),
                            ),
                          if (onEnd case final end?)
                            PopupMenuItem(
                              key: GroupRuleCardKeys.end,
                              value: end,
                              child: const Text('إنهاء'),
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
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 12),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      RuleTag(
                        key: GroupRuleCardKeys.modeFor(rule.id),
                        // The kind in force today: a later version's may
                        // differ.
                        label: (rule.current.mode ?? rule.mode).label,
                      ),
                      if (rule.reachesInWords case final reaches?)
                        RuleTag(
                          key: GroupRuleCardKeys.audienceFor(rule.id),
                          label: reaches,
                        ),
                      if (inheritedFrom case final service?)
                        RuleTag(
                          key: GroupRuleCardKeys.inheritedFor(rule.id),
                          isLocked: true,
                          label: switch (service) {
                            '' => 'من الخدمة',
                            _ when service.startsWith(_serviceWord) =>
                              'من $service',
                            _ => 'من $_serviceWord $service',
                          },
                        ),
                    ],
                  ),
                ),
                Text(
                  rule.datesInWords,
                  key: GroupRuleCardKeys.datesFor(rule.id),
                  style: secondaryStyle,
                ),
                if (rule.nextInWords case final next?)
                  Text(
                    next,
                    key: GroupRuleCardKeys.nextFor(rule.id),
                    style: secondaryStyle,
                  ),
                if (rule.setByName case final setBy?)
                  Text(
                    'اللي حطّه $setBy',
                    key: GroupRuleCardKeys.setByFor(rule.id),
                    style: secondaryStyle,
                  ),
                if (rule.current.countsInWords case final counts?)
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
  static Key audienceFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #audienceFor, ruleId));
  static Key countsFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #countsFor, ruleId));
  static Key openFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #openFor, ruleId));
  static Key modeFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #modeFor, ruleId));
  static Key datesFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #datesFor, ruleId));
  static Key nextFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #nextFor, ruleId));
  static Key setByFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #setByFor, ruleId));
  static Key inheritedFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #inheritedFor, ruleId));
  static Key menuFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #menuFor, ruleId));
}
