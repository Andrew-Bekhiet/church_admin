import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_error.dart';

extension RuleItemErrorInWords on RuleItemError {
  String messageIn(Translations texts, RuleItem item) => switch (this) {
    RuleItemError.noDay => texts.notebook.invalid.noDay,
    RuleItemError.targetOutOfRange => texts.notebookRules.item.targetOutOfRange(
      least: 1,
      most: item.maxTarget,
    ),
  };
}
