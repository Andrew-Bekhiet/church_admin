import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';

extension GroupRuleVersionInWords on GroupRuleVersion {
  String? countsIn(Translations texts) {
    final counted = RuleWeek.of(weekdays).items;
    final questions = counted
        .where((item) => item.onFirstDay.isQuestion)
        .length;
    final items = counted.length - questions;
    final parts = [
      if (items > 0) texts.notebookRules.summary.items(count: items),
      if (questions > 0)
        texts.notebookRules.summary.questions(count: questions),
    ];

    return parts.isEmpty ? null : parts.join(texts.notebook.listSeparator);
  }
}
