import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/group_rule_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/group_rule_card.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/widgets/servant_rule_read_only_view.dart';
import 'package:material_ui/material_ui.dart';

class GroupRuleScreen extends StatelessWidget {
  final CoreCohort cohort;
  final GroupRule rule;

  const GroupRuleScreen({required this.cohort, required this.rule, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return Scaffold(
      key: GroupRuleScreenKeys.content,
      appBar: AppBar(
        title: Text(texts.notebookRules.groupRules.single),
      ),
      body: ListView(
        padding: const EdgeInsetsDirectional.only(
          start: 16,
          top: 12,
          end: 16,
          bottom: 24,
        ),
        children: [
          GroupRuleCard(
            rule: rule,
            inheritedInWords: rule.inheritedIn(texts, cohort),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 12),
            child: ServantRuleReadOnlyView(weekdays: rule.current.weekdays),
          ),
        ],
      ),
    );
  }
}

abstract final class GroupRuleScreenKeys extends WidgetKeys {
  static const Key content = ValueKey((GroupRuleScreenKeys, #content));
}
