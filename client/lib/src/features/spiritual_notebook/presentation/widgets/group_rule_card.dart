import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One rule of a class or a service in «قانون <الفصل>»: its kind, its dates,
/// what its next version changes, who set it and its items in one line,
/// with «تعديل» and «إنهاء» in its menu when the caller may change it.
class GroupRuleCard extends StatelessWidget {
  static const String _serviceWord = 'خدمة';

  final GroupRule rule;

  /// The service the rule comes from when it is not the cohort's own; such
  /// a rule is read-only here.
  final String? inheritedFrom;
  final VoidCallback? onEdit;
  final VoidCallback? onEnd;

  const GroupRuleCard({
    required this.rule,
    this.inheritedFrom,
    this.onEdit,
    this.onEnd,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);
    final textTheme = TextTheme.of(context);
    final secondaryStyle = textTheme.bodyMedium?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );
    final items = rule.current.itemsInOneLine;

    return Card.outlined(
      key: GroupRuleCardKeys.selfFor(rule.id),
      color: colorScheme.surfaceContainerLowest,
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
                    // The kind in force today: a later version's may differ.
                    (rule.current.mode ?? rule.mode).label,
                    key: GroupRuleCardKeys.modeFor(rule.id),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onEdit != null || onEnd != null)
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
              ],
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
            if (items.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Text(
                  items,
                  key: GroupRuleCardKeys.itemsFor(rule.id),
                  style: textTheme.bodyMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (inheritedFrom case final service?)
              Text(
                switch (service) {
                  '' => 'من الخدمة',
                  _ when service.startsWith(_serviceWord) => 'من $service',
                  _ => 'من $_serviceWord $service',
                },
                key: GroupRuleCardKeys.inheritedFor(rule.id),
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
          ],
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
  static Key modeFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #modeFor, ruleId));
  static Key datesFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #datesFor, ruleId));
  static Key nextFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #nextFor, ruleId));
  static Key setByFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #setByFor, ruleId));
  static Key itemsFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #itemsFor, ruleId));
  static Key inheritedFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #inheritedFor, ruleId));
  static Key menuFor(String ruleId) =>
      ValueKey((GroupRuleCardKeys, #menuFor, ruleId));
}
