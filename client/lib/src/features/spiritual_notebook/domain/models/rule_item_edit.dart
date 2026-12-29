import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_question.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:equatable/equatable.dart';

/// A change to one item of a rule.
sealed class RuleItemEdit extends Equatable {
  final RuleItem item;

  const RuleItemEdit(this.item);

  RuleItemEdit withItem(RuleItem item) => switch (this) {
    SetRuleItem(:final days, :final target) => SetRuleItem(
      item,
      days,
      target: target,
    ),
    RemoveRuleItem() => RemoveRuleItem(item),
    SetRuleQuestion(:final question, :final days) => SetRuleQuestion(
      item,
      question,
      days,
    ),
    SetRuleVerses(:final verses, :final days) => SetRuleVerses(
      item,
      verses,
      days: days,
    ),
  };
}

/// Puts [item] on [days] and on no other; without them it stays on the days
/// that have it. Without a [target] each day that had it keeps its own.
final class SetRuleItem extends RuleItemEdit {
  final Set<CoreWeekday>? days;
  final int? target;

  @override
  List<Object?> get props => [item, days, target];

  const SetRuleItem(super.item, this.days, {this.target});
}

final class RemoveRuleItem extends RuleItemEdit {
  @override
  List<Object?> get props => [item];

  const RemoveRuleItem(super.item);
}

final class SetRuleQuestion extends RuleItemEdit {
  final RuleQuestion question;
  final Set<CoreWeekday> days;

  @override
  List<Object?> get props => [item, question, days];

  const SetRuleQuestion(super.item, this.question, this.days);
}

final class SetRuleVerses extends RuleItemEdit {
  final RuleVerses verses;

  /// Verses by day are on the weekdays of their dates whatever is chosen.
  final Set<CoreWeekday> days;

  @override
  List<Object?> get props => [item, verses, days];

  const SetRuleVerses(super.item, this.verses, {required this.days});
}
