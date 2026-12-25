import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// A change to one item of a rule.
sealed class RuleItemEdit extends Equatable {
  const RuleItemEdit();

  RuleWeek applyTo(RuleWeek week, RuleItem item);
}

/// Puts the item on [days] and on no other. Without a [target] each day that
/// had it keeps its own.
final class SetRuleItemDays extends RuleItemEdit {
  final Set<int> days;
  final int? target;

  @override
  List<Object?> get props => [days, target];

  const SetRuleItemDays(this.days, {this.target});

  @override
  RuleWeek applyTo(RuleWeek week, RuleItem item) =>
      week.withItemOn(item, days, target: target);
}

final class RemoveRuleItem extends RuleItemEdit {
  @override
  List<Object?> get props => const [];

  const RemoveRuleItem();

  @override
  RuleWeek applyTo(RuleWeek week, RuleItem item) => week.withoutItem(item.key);
}
