import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:equatable/equatable.dart';

/// One place on a rule's screen.
sealed class RuleEntry extends Equatable {
  RuleItem get item;

  bool get isInRule;

  bool get isRemoved;

  /// The days and targets an editor starts from; none for an item that was
  /// never in the rule.
  RuleItemByDay? get lastHeld;

  RuleItemSection get section => item.section;

  const RuleEntry();

  /// Without a last day the Core counted for other dates of the rule; one
  /// after [endsOn] still says that the rule ends first.
  RuleEntry withoutOldLastDay(CairoDay? endsOn) => switch (this) {
    HeldRuleEntry(:final held) => HeldRuleEntry(
      held.withoutLastDayUpTo(endsOn),
    ),
    RemovedRuleEntry(:final lastHeld) => RemovedRuleEntry(
      lastHeld.withoutLastDayUpTo(endsOn),
    ),
    OfferedRuleEntry() => this,
  };
}

/// An item the rule has.
final class HeldRuleEntry extends RuleEntry {
  /// Of the whole week, or of the one day picked.
  final RuleItemByDay held;

  /// Of the one day picked, else of every day it has.
  final bool isOfOneDay;

  @override
  RuleItem get item => held.whole;

  @override
  bool get isInRule => true;

  @override
  bool get isRemoved => false;

  @override
  RuleItemByDay get lastHeld => held;

  @override
  List<Object?> get props => [held, isOfOneDay];

  const HeldRuleEntry(this.held) : isOfOneDay = false;

  HeldRuleEntry.onDay(CoreWeekday day, RuleItem item)
    : held = RuleItemByDay({day: item}),
      isOfOneDay = true;
}

/// An item the rule does not have and may take.
final class OfferedRuleEntry extends RuleEntry {
  @override
  final RuleItem item;

  @override
  bool get isInRule => false;

  @override
  bool get isRemoved => false;

  @override
  RuleItemByDay? get lastHeld => null;

  @override
  List<Object?> get props => [item];

  const OfferedRuleEntry(this.item);
}

/// An item the rule that was read had, since removed.
final class RemovedRuleEntry extends OfferedRuleEntry {
  @override
  final RuleItemByDay lastHeld;

  @override
  bool get isRemoved => true;

  @override
  List<Object?> get props => [lastHeld];

  RemovedRuleEntry(this.lastHeld) : super(lastHeld.whole);
}
