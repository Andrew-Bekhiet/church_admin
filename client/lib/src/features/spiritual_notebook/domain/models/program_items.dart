import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:collection/collection.dart';

/// What the program's own items say about the items of a rule.
extension ProgramItems on List<RuleItem> {
  bool offers(RuleItem item) => any((offered) => offered.key == item.key);

  /// Whether [item] is a core item: a program item the program marks core.
  /// Free items and readings never are.
  bool marksCore(RuleItem item) =>
      item.core || any((offered) => offered.key == item.key && offered.core);

  /// [week] as the start of a rule of the other kind, [mode].
  RuleWeek weekTurnedInto(GroupRuleMode mode, RuleWeek week) => RuleWeek.of([
    for (final day in week.weekdays)
      RuleWeekday(
        weekday: day.weekday,
        items: switch (mode) {
          GroupRuleMode.add => day.items.whereNot(_alreadyGives).toList(),
          GroupRuleMode.replace => [
            ...day.items,
            ...whereNot(
              (offered) => day.items.any((item) => item.key == offered.key),
            ),
          ],
        },
      ),
  ]);

  // Whether [item] is a program item at no more than the program's target:
  // a member has it already.
  bool _alreadyGives(RuleItem item) => any(
    (offered) => offered.key == item.key && item.target <= offered.target,
  );
}
