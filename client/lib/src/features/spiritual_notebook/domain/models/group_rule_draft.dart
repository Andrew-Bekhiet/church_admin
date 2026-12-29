import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort_kind.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/ends_on_change.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_audience.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_draft_problem.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule_mode.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_items.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_edits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_edit.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_outside_dates.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// A class's or service's rule as it is being written: its kind, who it is
/// for, its dates and its items on each weekday.
sealed class GroupRuleDraft extends Equatable {
  final CairoDay today;
  final GroupRuleMode mode;

  /// A new rule's first day, or the day an edit takes over.
  final CairoDay startsOn;

  /// The last day; none while the rule stays open.
  final CairoDay? endsOn;

  /// The week the edits are made on; empty for a new rule.
  final RuleWeek weekAsRead;
  final RuleEdits edits;

  /// The items the servant edited or added, so one taken out stays listed.
  final List<RuleItem> addedItems;

  /// The program items the rule may hold: what a full rule starts from.
  final List<RuleItem> programItems;

  List<GroupAudience> get audiences;

  /// Whether the servant picks who it is for.
  bool get canChooseAudience => false;

  /// How many people it reaches today; none while the Core has not counted.
  int? get reaches => null;

  /// The first day it may start.
  CairoDay get earliestStart;

  /// The week the Core holds; empty for a rule not on it yet. A change of
  /// kind changes [week], so that does not say.
  RuleWeek get savedWeek;

  /// The last day the rule already has; none while it is open or not saved.
  CairoDay? get savedEndsOn => null;

  /// Whether its first or last day is no longer the one it was opened with.
  bool get movesDates => false;

  /// The kind [weekAsRead] is of.
  GroupRuleMode get readMode;

  /// Each item once, those taken out of the week included.
  List<RuleItem> get listedItems {
    final held = [for (final grouped in _startingWeek.items) grouped.whole];

    return [
      ...held,
      for (final added in addedItems)
        if (held.every((item) => item.key != added.key)) added,
    ];
  }

  RuleWeek get week => edits.applyTo(_startingWeek);

  // The week the kind starts from, always worked out from [weekAsRead]. A
  // full rule gains the program items each day lacks. Added items drop the
  // program items that add nothing and keep those raised.
  RuleWeek get _startingWeek => mode == readMode
      ? weekAsRead
      : programItems.weekTurnedInto(mode, weekAsRead);

  List<RuleWeekday> get weekdays => week.weekdays;

  List<RuleEntry> get entries {
    final listed = week.entriesAsDraftOf(
      _startingWeek,
      offered: [...programItems, ...listedItems.whereNot(programItems.offers)],
      savedWeek: savedWeek,
    );

    return movesDates
        ? [for (final entry in listed) entry.withoutOldLastDay(endsOn)]
        : listed;
  }

  /// Why it cannot be saved yet; none when it can.
  GroupRuleDraftProblem? get problem => GroupRuleDraftProblem.firstOf(this);

  VersesOutsideDates? get versesOutsideDates => week.firstVersesOutside(
    saved: savedWeek,
    startsOn: startsOn,
    endsOn: endsOn,
    savedEndsOn: savedEndsOn,
  );

  RuleWeek get weekBeforeChange => savedWeekOn(
    startsOn.daysSince(today) > 0 ? startsOn.plusDays(-1) : today,
  );

  List<RuleItem> get programItemsToAdd => [
    for (final offered in programItems)
      if (week.itemWith(offered.key) == null) offered,
  ];

  @override
  List<Object?> get props => [
    today,
    mode,
    startsOn,
    endsOn,
    weekAsRead,
    edits,
    addedItems,
    programItems,
  ];

  const GroupRuleDraft({
    required this.today,
    required this.mode,
    required this.startsOn,
    required this.weekAsRead,
    required this.programItems,
    this.edits = const RuleEdits(),
    this.addedItems = const [],
    this.endsOn,
  });

  RuleWeek savedWeekOn(CairoDay day);

  bool isChangedFrom(GroupRuleDraft opened) =>
      (mode, startsOn, endsOn) !=
          (opened.mode, opened.startsOn, opened.endsOn) ||
      !const ListEquality<GroupAudience>().equals(
        audiences,
        opened.audiences,
      ) ||
      week != opened.week;

  /// Days left as they were are written out: the other kind's week may not have
  /// [edit]'s item at all.
  GroupRuleDraft withItemEdit(RuleItemEdit edit) => copyWith(
    edits: edits.withEdit(
      switch (edit) {
        SetRuleItem(:final item, days: null, :final target) => SetRuleItem(
          item,
          week.itemWith(item.key)?.days,
          target: target,
        ),
        _ => edit,
      },
      savedWeek: _startingWeek,
    ),
    addedItems: _listing(edit.item),
  );

  /// An item already in the week stays as it is; one taken out returns to
  /// the days it had, and a new one takes [days].
  GroupRuleDraft withItemAdded(RuleItem item, {Set<CoreWeekday>? days}) =>
      week.itemWith(item.key) != null
      ? this
      : copyWith(
          edits: edits.withEdit(
            SetRuleItem(
              item,
              (_startingWeek.itemWith(item.key) ??
                          weekAsRead.itemWith(item.key))
                      ?.days ??
                  days ??
                  WeekdaySet.everyDay.days,
            ),
            savedWeek: _startingWeek,
          ),
          addedItems: _listing(item),
        );

  GroupRuleDraft withAudienceToggled(GroupAudience _) => copyWith();

  /// No first day comes before [earliestStart].
  GroupRuleDraft startingOn(CairoDay day) =>
      day.daysSince(earliestStart) < 0 ? this : copyWith(startsOn: day);

  /// A first day that [today] has passed moves to it.
  GroupRuleDraft withToday(CairoDay today) => copyWith(
    today: today,
    startsOn: startsOn.daysSince(today) < 0 ? today : startsOn,
  );

  /// The same draft turned into [mode]; the edits stay.
  GroupRuleDraft withMode(GroupRuleMode mode) => copyWith(mode: mode);

  /// [endsOn] is a function so that the last day can be taken off:
  /// `endsOn: () => null`.
  GroupRuleDraft copyWith({
    CairoDay? today,
    GroupRuleMode? mode,
    CairoDay? startsOn,
    CairoDay? Function()? endsOn,
    RuleEdits? edits,
    List<RuleItem>? addedItems,
  });

  List<RuleItem> _listing(RuleItem item) => [
    ...addedItems,
    if (addedItems.every((added) => added.key != item.key)) item,
  ];
}

/// A rule that is not on the Core yet.
final class NewGroupRuleDraft extends GroupRuleDraft {
  @override
  final List<GroupAudience> audiences;

  /// On a service, by the priest.
  @override
  final bool canChooseAudience;

  @override
  CairoDay get earliestStart => today;

  @override
  RuleWeek get savedWeek => RuleWeek.of(const []);

  @override
  GroupRuleMode get readMode => GroupRuleMode.add;

  @override
  List<Object?> get props => [...super.props, audiences, canChooseAudience];

  const NewGroupRuleDraft({
    required this.audiences,
    required this.canChooseAudience,
    required super.today,
    required super.mode,
    required super.startsOn,
    required super.weekAsRead,
    required super.programItems,
    super.edits,
    super.addedItems,
    super.endsOn,
  });

  /// Added items, for the cohort's own people, from [today], open and empty.
  NewGroupRuleDraft.forCohort(
    CoreCohort cohort, {
    required CairoDay today,
    required List<RuleItem> programItems,
  }) : this(
         today: today,
         mode: GroupRuleMode.add,
         startsOn: today,
         weekAsRead: RuleWeek.of(const []),
         programItems: programItems,
         audiences: [cohort.ownAudience],
         canChooseAudience:
             cohort.kind == CoreCohortKind.service && cohort.canSetServantsRule,
       );

  @override
  RuleWeek savedWeekOn(CairoDay day) => savedWeek;

  /// One audience always stays.
  @override
  NewGroupRuleDraft withAudienceToggled(GroupAudience audience) {
    if (!canChooseAudience) return this;
    final toggled = GroupAudience.values
        .where(
          (shown) => shown == audience
              ? !audiences.contains(shown)
              : audiences.contains(shown),
        )
        .toList();

    return toggled.isEmpty ? this : copyWith(audiences: toggled);
  }

  @override
  NewGroupRuleDraft copyWith({
    CairoDay? today,
    GroupRuleMode? mode,
    List<GroupAudience>? audiences,
    CairoDay? startsOn,
    CairoDay? Function()? endsOn,
    RuleEdits? edits,
    List<RuleItem>? addedItems,
  }) => NewGroupRuleDraft(
    today: today ?? this.today,
    mode: mode ?? this.mode,
    audiences: audiences ?? this.audiences,
    canChooseAudience: canChooseAudience,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn == null ? this.endsOn : endsOn(),
    weekAsRead: weekAsRead,
    edits: edits ?? this.edits,
    addedItems: addedItems ?? this.addedItems,
    programItems: programItems,
  );
}

/// A new version of [rule], which updates the same rule.
final class EditedGroupRuleDraft extends GroupRuleDraft {
  final GroupRule rule;

  @override
  List<GroupAudience> get audiences => rule.audiences;

  @override
  int get reaches => rule.reaches;

  @override
  CairoDay? get savedEndsOn => CairoDay.tryParseWire(rule.endsOn);

  @override
  bool get movesDates =>
      startsOn != rule.editsStartOn(today) || endsOn != savedEndsOn;

  @override
  RuleWeek get savedWeek => RuleWeek.of(rule.latestVersion.weekdays);

  @override
  GroupRuleMode get readMode => rule.latestMode;

  /// Today, or the rule's first day when that is later.
  @override
  CairoDay get earliestStart => switch (CairoDay.tryParseWire(rule.startsOn)) {
    final start? when start.daysSince(today) > 0 => start,
    _ => today,
  };

  /// Whether the edit turns added items into each person's whole rule.
  bool get becomesFullRule =>
      rule.latestMode == GroupRuleMode.add && mode == GroupRuleMode.replace;

  /// What the edit does to the rule's last day.
  EndsOnChange get endsOnChange =>
      EndsOnChange.between(rule.endsOn, endsOn?.wire);

  @override
  List<Object?> get props => [...super.props, rule];

  const EditedGroupRuleDraft({
    required this.rule,
    required super.today,
    required super.mode,
    required super.startsOn,
    required super.weekAsRead,
    required super.programItems,
    super.edits,
    super.addedItems,
    super.endsOn,
  });

  /// The rule's latest version and its kind, from the day that version
  /// starts, the rule starts or today, whichever is latest.
  factory EditedGroupRuleDraft.of(
    GroupRule rule, {
    required CairoDay today,
    required List<RuleItem> programItems,
  }) {
    final version = rule.latestVersion;

    return EditedGroupRuleDraft(
      today: today,
      rule: rule,
      mode: rule.latestMode,
      startsOn: rule.editsStartOn(today),
      endsOn: CairoDay.tryParseWire(rule.endsOn),
      weekAsRead: RuleWeek.of(version.weekdays),
      programItems: programItems,
    );
  }

  @override
  RuleWeek savedWeekOn(CairoDay day) => rule.weekOn(day);

  @override
  EditedGroupRuleDraft copyWith({
    CairoDay? today,
    GroupRuleMode? mode,
    CairoDay? startsOn,
    CairoDay? Function()? endsOn,
    RuleEdits? edits,
    List<RuleItem>? addedItems,
  }) => EditedGroupRuleDraft(
    today: today ?? this.today,
    rule: rule,
    mode: mode ?? this.mode,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn == null ? this.endsOn : endsOn(),
    weekAsRead: weekAsRead,
    edits: edits ?? this.edits,
    addedItems: addedItems ?? this.addedItems,
    programItems: programItems,
  );
}
