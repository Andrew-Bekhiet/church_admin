import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_version.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';
import 'package:collection/collection.dart';

extension GroupRuleVersionInWords on GroupRuleVersion {
  /// Its items in one line, each once, in the order the week first has them
  /// («صلاة قبل الأكل، أعمال الرسل (إصحاح في اليوم)»); empty when it has
  /// none.
  String itemsIn(Translations texts) => EqualitySet<RuleItem>.from(
    EqualityBy<RuleItem, String>((item) => item.key),
    weekdays.expand((day) => day.items),
  ).map((item) => item.summaryIn(texts)).join(texts.notebook.listSeparator);
}
