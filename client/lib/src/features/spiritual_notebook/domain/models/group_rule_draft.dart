import 'package:church_admin/church_admin.dart';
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

  /// The first day it may start.
  CairoDay get earliestStart;

  /// The kind [weekAsRead] is of.
  GroupRuleMode get readMode;

  /// Each item once, those taken out of the week included.
  List<RuleItem> get items {
    final held = [for (final grouped in _startingWeek.items) grouped.first];

    return [
      ...held,
      for (final added in addedItems)
        if (held.every((item) => item.key != added.key)) added,
    ];
  }

  RuleWeek get week => edits.applyTo(_startingWeek);

  /// The week the kind starts from, always worked out from [weekAsRead]. A
  /// full rule gains the program items each day lacks. Added items drop the
  /// program items that add nothing and keep those raised.
  RuleWeek get _startingWeek {
    if (mode == readMode) return weekAsRead;

    return RuleWeek.of([
      for (final day in weekAsRead.weekdays)
        RuleWeekday(
          weekday: day.weekday,
          items: switch (mode) {
            GroupRuleMode.add => day.items.whereNot(_addsNothing).toList(),
            GroupRuleMode.replace => [
              ...day.items,
              ..._programItemsMissingFrom(day.items),
            ],
          },
        ),
    ]);
  }

  List<RuleWeekday> get weekdays => week.weekdays;

  List<RuleEntry> get entries => week.entriesAsDraftOf(
    _startingWeek,
    offered: [...programItems, ...items.whereNot(_isProgramItem)],
  );

  List<RuleItem> get programItemsToAdd => [
    for (final offered in programItems)
      if (week.itemWith(offered.key) == null) offered,
  ];

  /// Why it cannot be saved yet; none when it can.
  GroupRuleDraftProblem? get problem {
    if (weekdays.every((day) => day.items.isEmpty)) {
      return GroupRuleDraftProblem.noItems;
    }
    if (mode == GroupRuleMode.replace &&
        weekdays.any(
          (day) => day.items.isNotEmpty && !day.items.any(_isCore),
        )) {
      return GroupRuleDraftProblem.dayWithoutCoreItem;
    }
    if (endsOn case final end? when startsOn.daysSince(end) > 0) {
      return GroupRuleDraftProblem.endsBeforeStart;
    }

    return null;
  }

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

  bool isChangedFrom(GroupRuleDraft opened) =>
      (mode, startsOn, endsOn) !=
          (opened.mode, opened.startsOn, opened.endsOn) ||
      !const ListEquality<GroupAudience>().equals(
        audiences,
        opened.audiences,
      ) ||
      week != opened.week;

  /// Days left as they were are written out: the other kind's week may not have
  /// [item] at all.
  GroupRuleDraft withItemEdit(RuleItem item, RuleItemEdit edit) => copyWith(
    edits: edits.withEdit(
      item,
      switch (edit) {
        SetRuleItem(days: null, :final target) => SetRuleItem(
          week.itemWith(item.key)?.days,
          target: target,
        ),
        _ => edit,
      },
      saved: _startingWeek,
    ),
    addedItems: _listing(item),
  );

  /// An item already in the week stays as it is; one taken out returns to
  /// the days it had.
  GroupRuleDraft withItemAdded(RuleItem item) => week.itemWith(item.key) != null
      ? this
      : copyWith(
          edits: edits.withItemAdded(item, saved: _startingWeek),
          addedItems: _listing(item),
        );

  /// A first day that [today] has passed moves to it.
  GroupRuleDraft onDay(CairoDay today) => copyWith(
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

  bool _isProgramItem(RuleItem item) =>
      programItems.any((offered) => offered.key == item.key);

  List<RuleItem> _programItemsMissingFrom(List<RuleItem> held) => programItems
      .whereNot((offered) => held.any((item) => item.key == offered.key))
      .toList();

  /// Whether [item] is a core item: a program item the program marks core.
  /// Free items and readings never are.
  bool _isCore(RuleItem item) =>
      item.core ||
      programItems.any((offered) => offered.key == item.key && offered.core);

  /// Whether [item] is a program item at no more than the program's target:
  /// a member has it already.
  bool _addsNothing(RuleItem item) => programItems.any(
    (offered) => offered.key == item.key && item.target <= offered.target,
  );
}

/// A rule that is not on the Core yet.
final class NewGroupRuleDraft extends GroupRuleDraft {
  @override
  final List<GroupAudience> audiences;

  /// Whether the servant picks who it is for: on a service, by the priest.
  final bool canChooseAudience;

  @override
  CairoDay get earliestStart => today;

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
         audiences: [
           if (cohort.isServantsCohort)
             GroupAudience.servants
           else
             GroupAudience.members,
         ],
         canChooseAudience:
             cohort.kind == CoreCohortKind.service && cohort.canSetServantsRule,
       );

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
  EndsOnChange get endsOnChange => switch ((rule.endsOn, endsOn?.wire)) {
    (final before, final after) when before == after => const KeepEndsOn(),
    (_, null) => const ClearEndsOn(),
    (_, final after?) => SetEndsOn(after),
  };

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
      startsOn: [
        today,
        ?CairoDay.tryParseWire(rule.startsOn),
        ?CairoDay.tryParseWire(version.effectiveDate),
      ].reduce((latest, day) => day.daysSince(latest) > 0 ? day : latest),
      endsOn: CairoDay.tryParseWire(rule.endsOn),
      weekAsRead: RuleWeek.of(version.weekdays),
      programItems: programItems,
    );
  }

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
