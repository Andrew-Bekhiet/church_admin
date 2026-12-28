import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class GroupRuleTags extends StatelessWidget {
  final GroupRule rule;
  final String? inheritedFrom;

  const GroupRuleTags({required this.rule, this.inheritedFrom, super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 12),
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        RuleTag(
          key: GroupRuleTagsKeys.modeFor(rule.id),
          // The kind in force today: a later version's may differ.
          label: (rule.current.mode ?? rule.mode).label,
        ),
        if (rule.audiences.inWords case final audiences?)
          RuleTag(
            key: GroupRuleTagsKeys.audienceFor(rule.id),
            label: audiences,
          ),
        if (inheritedFrom case final service?)
          RuleTag(
            key: GroupRuleTagsKeys.inheritedFor(rule.id),
            isLocked: true,
            label: switch (service) {
              '' => 'من الخدمة',
              _ => 'من ${ItemSource.serviceInWords(service)}',
            },
          ),
      ],
    ),
  );
}

abstract final class GroupRuleTagsKeys extends WidgetKeys {
  static Key modeFor(String ruleId) =>
      ValueKey((GroupRuleTagsKeys, #modeFor, ruleId));
  static Key audienceFor(String ruleId) =>
      ValueKey((GroupRuleTagsKeys, #audienceFor, ruleId));
  static Key inheritedFor(String ruleId) =>
      ValueKey((GroupRuleTagsKeys, #inheritedFor, ruleId));
}
