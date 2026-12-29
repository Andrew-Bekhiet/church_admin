import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_section.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:equatable/equatable.dart';

/// One place on a rule's screen.
sealed class RuleEntry extends Equatable {
  RuleItem get item;

  bool get isInRule;

  bool get isRemoved;

  String get tileCaption;

  String? get numberInWords;

  String? get daysInWords;

  /// A reading's chapters and how many a day; none for any other item.
  String? get readingInWords =>
      item.reading == null ? null : item.detailInWords;

  /// The days and targets an editor starts from; none for an item that was
  /// never in the rule.
  RuleItemByDay? get lastHeld;

  RuleItemSection get section => item.section;

  const RuleEntry();

  List<RuleEntrySource> sources({
    Iterable<CoreCohort> known = const [],
    bool toItsWriter = false,
  });

  List<String> raisesInWords({Iterable<CoreCohort> known = const []});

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

  /// None once a day is picked: every entry is of that day.
  @override
  final String? daysInWords;

  @override
  RuleItem get item => held.whole;

  @override
  bool get isInRule => true;

  @override
  bool get isRemoved => false;

  @override
  RuleItemByDay get lastHeld => held;

  /// None for an item that is only done or not done.
  @override
  String? get numberInWords => item.isCheck ? null : held.targetInWords;

  /// The daily number, or each number with its days where they differ; none
  /// for an item only done or not done, or a reading that is the same each day.
  List<String> get targetsInWords => switch (held.commonTarget) {
    _ when item.isCheck => const [],
    null => held.targetsWithDaysInWords,
    _ when item.reading != null => const [],
    _ => ['×${held.targetInWords}'],
  };

  /// None where [targetsInWords] already names the days.
  String? get daysBesideTargetsInWords =>
      held.commonTarget == null ? null : daysInWords;

  /// Under a number, what the number counts.
  @override
  String get tileCaption =>
      (item.isCheck ? null : held.unitInWords) ?? item.tileName;

  /// Where its days differ in it, no number of chapters a day.
  @override
  String? get readingInWords => switch (item.reading) {
    final reading? when held.commonTarget == null =>
      t.notebookRules.item.differingChaptersPerDay(
        chapters: reading.chaptersInWords,
      ),
    _ => super.readingInWords,
  };

  @override
  List<Object?> get props => [held, daysInWords];

  HeldRuleEntry(this.held) : daysInWords = held.daysInWords;

  HeldRuleEntry.onDay(CoreWeekday day, RuleItem item)
    : held = RuleItemByDay({day: item}),
      daysInWords = null;

  String lockedInWords({Iterable<CoreCohort> known = const []}) => [
    for (final source in sources(known: known)) source.label,
    t.notebookRules.item.changedThere,
  ].join('. ');

  /// Each rule it comes from once. Where its days differ in it, only the
  /// classes' and services' rules, each with its days.
  @override
  List<RuleEntrySource> sources({
    Iterable<CoreCohort> known = const [],
    bool toItsWriter = false,
  }) => [
    for (final part in held.splitByNonNull((item) => item.source))
      if (part.onFirstDay.source case final source?)
        if (source.tagInWords(known: known, toItsWriter: toItsWriter)
            case final words?)
          if (_daysOf(part) case final days?) ...[
            if (source.kind == RuleSource.cohort)
              RuleEntrySource(words, daysInWords: days),
          ] else
            RuleEntrySource(words),
  ];

  /// Each raise once, with its days when others have none or another one.
  @override
  List<String> raisesInWords({Iterable<CoreCohort> known = const []}) => [
    for (final raised in held.splitByNonNull(
      (item) => switch (item.raisedBy) {
        final rule? => (rule, item.target),
        null => null,
      },
    ))
      if (raised.onFirstDay.raisedInWords(known: known) case final words?)
        switch (_daysOf(raised)) {
          final days? => '$words: $days',
          null => words,
        },
  ];

  // None when [part] is on all its days.
  String? _daysOf(RuleItemByDay part) =>
      part.days.length == held.days.length ? null : part.daysInWords;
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
  String get tileCaption => item.tileName;

  @override
  String? get numberInWords => null;

  @override
  String? get daysInWords => null;

  @override
  RuleItemByDay? get lastHeld => null;

  @override
  List<Object?> get props => [item];

  const OfferedRuleEntry(this.item);

  @override
  List<RuleEntrySource> sources({
    Iterable<CoreCohort> known = const [],
    bool toItsWriter = false,
  }) => const [];

  @override
  List<String> raisesInWords({Iterable<CoreCohort> known = const []}) =>
      const [];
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
