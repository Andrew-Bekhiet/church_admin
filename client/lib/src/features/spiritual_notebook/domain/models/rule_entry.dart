import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// One place on a rule's screen.
sealed class RuleEntry extends Equatable {
  RuleItem get item;

  String get tileName;

  /// A reading's chapters and how many a day; none for any other item.
  String? get readingInWords =>
      item.reading == null ? null : item.detailInWords;

  /// The days and targets an editor starts from; none for an item that was
  /// never in the rule.
  GroupedRuleItem? get lastHeld;

  RuleItemSection get section => item.section;

  const RuleEntry();
}

/// An item the rule has.
final class HeldRuleEntry extends RuleEntry {
  /// Of the whole week, or of the one day picked.
  final GroupedRuleItem held;

  /// None once a day is picked: every entry is of that day.
  final String? daysInWords;

  @override
  RuleItem get item => held.first;

  @override
  GroupedRuleItem get lastHeld => held;

  /// None for an item that is only done or not done.
  String? get numberInWords => item.isCheck ? null : held.targetInWords;

  /// The daily number, or each number with its days where they differ; none
  /// for an item only done or not done, or a reading that is the same each day.
  List<String> get targetsInWords => switch (held.target) {
    _ when item.isCheck => const [],
    null => held.targetsWithDaysInWords,
    _ when item.reading != null => const [],
    _ => ['×${held.targetInWords}'],
  };

  /// Under a number, what the number counts.
  @override
  String get tileName =>
      (item.isCheck ? null : held.unitInWords) ?? item.tileName;

  /// Where its days differ in it, no number of chapters a day.
  @override
  String? get readingInWords => switch (item.reading) {
    final reading? when held.target == null =>
      '${reading.chaptersInWords}، إصحاحات في اليوم',
    _ => super.readingInWords,
  };

  @override
  List<Object?> get props => [held, daysInWords];

  HeldRuleEntry(this.held) : daysInWords = held.daysInWords;

  HeldRuleEntry.onDay(int day, RuleItem item)
    : held = GroupedRuleItem({day: item}),
      daysInWords = null;

  /// Each rule it comes from once. Where its days differ in it, only the
  /// classes' and services' rules, each with its days.
  List<({String label, bool namesDays})> sources({
    Iterable<CoreCohort> known = const [],
  }) => [
    for (final part in held.splitBy((item) => item.source))
      if (part.first.source case final source?)
        if (source.tagInWords(known: known) case final words?)
          if (_daysOf(part) case final days?) ...[
            if (source.kind == RuleSource.cohort)
              (label: '$words: $days', namesDays: true),
          ] else
            (label: words, namesDays: false),
  ];

  /// Each raise once, with its days when others have none or another one.
  List<String> raisesInWords({Iterable<CoreCohort> known = const []}) => [
    for (final raised in held.splitBy(
      (item) => switch (item.raisedBy) {
        final rule? => (rule, item.target),
        null => null,
      },
    ))
      if (raised.first.raisedInWords(known: known) case final words?)
        switch (_daysOf(raised)) {
          final days? => '$words: $days',
          null => words,
        },
  ];

  /// None when [part] is on all its days.
  String? _daysOf(GroupedRuleItem part) =>
      part.days.length == held.days.length ? null : part.daysInWords;
}

/// An item the rule does not have and may take.
final class OfferedRuleEntry extends RuleEntry {
  @override
  final RuleItem item;

  @override
  String get tileName => item.tileName;

  @override
  GroupedRuleItem? get lastHeld => null;

  @override
  List<Object?> get props => [item];

  const OfferedRuleEntry(this.item);
}

/// An item the rule that was read had, since removed.
final class RemovedRuleEntry extends OfferedRuleEntry {
  @override
  final GroupedRuleItem lastHeld;

  @override
  List<Object?> get props => [lastHeld];

  RemovedRuleEntry(this.lastHeld) : super(lastHeld.first);
}
