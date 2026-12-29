import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_audiences_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/rule_tag.dart';
import 'package:material_ui/material_ui.dart';

class GroupRuleTags extends StatelessWidget {
  final GroupRule rule;
  final String? inheritedInWords;

  const GroupRuleTags({required this.rule, this.inheritedInWords, super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(end: 12),
    child: Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        RuleTag(
          key: GroupRuleTagsKeys.modeFor(rule.id),
          label: Translations.of(context).notebookRules.groupRules
              .mode(mode: rule.currentMode),
        ),
        if (rule.audiences.inWords case final audiences?)
          RuleTag(
            key: GroupRuleTagsKeys.audienceFor(rule.id),
            label: audiences,
          ),
        if (inheritedInWords case final inherited?)
          RuleTag(
            key: GroupRuleTagsKeys.inheritedFor(rule.id),
            isLocked: true,
            label: inherited,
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
