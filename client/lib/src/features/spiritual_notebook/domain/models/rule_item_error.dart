import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';

enum RuleItemError {
  noDay,
  targetOutOfRange;

  String messageFor(RuleItem item) => switch (this) {
    noDay => t.notebook.invalid.noDay,
    targetOutOfRange => t.notebookRules.item.targetOutOfRange(
      least: 1,
      most: item.maxTarget,
    ),
  };
}
