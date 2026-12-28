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

  final ListedRuleWeek listing;

  /// The program items the rule may hold: what a full rule starts from.
  final List<RuleItem> programItems;

  List<GroupAudience> get audiences;

  /// The first day it may start.
  CairoDay get earliestStart;

  List<RuleItem> get items => listing.items;

  RuleWeek get week => listing.week;

  List<RuleWeekday> get weekdays => week.weekdays;

  List<RuleEntry> get entries => week.entriesAsDraftOf(
    listing.weekAsRead,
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
    listing,
    programItems,
  ];

  const GroupRuleDraft({
    required this.today,
    required this.mode,
    required this.startsOn,
    required this.listing,
    required this.programItems,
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

  GroupRuleDraft withItemEdit(RuleItem item, RuleItemEdit edit) =>
      copyWith(listing: listing.withEdit(item, edit));

  /// An item already in the week stays as it is; one taken out returns to
  /// the days it had.
  GroupRuleDraft withItemAdded(RuleItem item) => week.itemWith(item.key) != null
      ? this
      : withItemEdit(
          item,
          SetRuleItemDays(
            listing.weekAsRead.itemWith(item.key)?.days ??
                WeekdaySet.everyDay.days,
          ),
        );

  /// A first day that [today] has passed moves to it.
  GroupRuleDraft onDay(CairoDay today) => copyWith(
    today: today,
    startsOn: startsOn.daysSince(today) < 0 ? today : startsOn,
  );

  /// The same draft turned into [mode], with the items that kind starts from.
  GroupRuleDraft withMode(GroupRuleMode mode);

  /// [endsOn] is a function so that the last day can be taken off:
  /// `endsOn: () => null`.
  GroupRuleDraft copyWith({
    CairoDay? today,
    GroupRuleMode? mode,
    CairoDay? startsOn,
    CairoDay? Function()? endsOn,
    ListedRuleWeek? listing,
  });

  bool _isProgramItem(RuleItem item) =>
      programItems.any((offered) => offered.key == item.key);

  List<RuleItem> _programItemsMissingFrom(List<RuleItem> held) => programItems
      .whereNot((offered) => held.any((item) => item.key == offered.key))
      .toList();

  RuleWeek _eachDay(List<RuleItem> Function(List<RuleItem> items) change) =>
      RuleWeek.of([
        for (final day in weekdays)
          RuleWeekday(weekday: day.weekday, items: change(day.items)),
      ]);

  /// Whether [item] is a core item: a program item the program marks core.
  /// Free items and readings never are.
  bool _isCore(RuleItem item) =>
      item.core ||
      programItems.any((offered) => offered.key == item.key && offered.core);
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
  List<Object?> get props => [...super.props, audiences, canChooseAudience];

  const NewGroupRuleDraft({
    required this.audiences,
    required this.canChooseAudience,
    required super.today,
    required super.mode,
    required super.startsOn,
    required super.listing,
    required super.programItems,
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
         listing: ListedRuleWeek.of(RuleWeek.of(const [])),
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

  /// Starts again from what the kind starts with, keeping the free items and
  /// readings.
  @override
  NewGroupRuleDraft withMode(GroupRuleMode mode) => switch (mode) {
    GroupRuleMode.add => copyWith(
      mode: mode,
      listing: ListedRuleWeek(_eachDay(_ownItems), items: _ownItems(items)),
    ),
    GroupRuleMode.replace => copyWith(
      mode: mode,
      listing: ListedRuleWeek(
        _eachDay((items) => [...programItems, ..._ownItems(items)]),
        items: [...programItems, ..._ownItems(items)],
      ),
    ),
  };

  @override
  NewGroupRuleDraft copyWith({
    CairoDay? today,
    GroupRuleMode? mode,
    List<GroupAudience>? audiences,
    CairoDay? startsOn,
    CairoDay? Function()? endsOn,
    ListedRuleWeek? listing,
  }) => NewGroupRuleDraft(
    today: today ?? this.today,
    mode: mode ?? this.mode,
    audiences: audiences ?? this.audiences,
    canChooseAudience: canChooseAudience,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn == null ? this.endsOn : endsOn(),
    listing: listing ?? this.listing,
    programItems: programItems,
  );

  /// The free items and readings of [items].
  List<RuleItem> _ownItems(List<RuleItem> items) =>
      items.whereNot(_isProgramItem).toList();
}

/// A new version of [rule], which updates the same rule.
final class EditedGroupRuleDraft extends GroupRuleDraft {
  final GroupRule rule;

  @override
  List<GroupAudience> get audiences => rule.audiences;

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
    required super.listing,
    required super.programItems,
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
      listing: ListedRuleWeek.of(RuleWeek.of(version.weekdays)),
      programItems: programItems,
    );
  }

  /// Keeps the free items and readings. Turned into a full rule, it gains the
  /// program items each day lacks. Turned into added items, it drops the
  /// program items that add nothing and keeps those it raised.
  @override
  EditedGroupRuleDraft withMode(GroupRuleMode mode) {
    switch (mode) {
      case GroupRuleMode.add:
        final raised = _eachDay(
          (items) => items.whereNot(_addsNothing).toList(),
        );

        return copyWith(
          mode: mode,
          listing: ListedRuleWeek(
            raised,
            items: [
              for (final item in items)
                if (!_isProgramItem(item) || raised.itemWith(item.key) != null)
                  item,
            ],
          ),
        );

      case GroupRuleMode.replace:
        return copyWith(
          mode: mode,
          listing: ListedRuleWeek(
            _eachDay(
              (items) => [...items, ..._programItemsMissingFrom(items)],
            ),
            items: [...items, ..._programItemsMissingFrom(items)],
          ),
        );
    }
  }

  @override
  EditedGroupRuleDraft copyWith({
    CairoDay? today,
    GroupRuleMode? mode,
    CairoDay? startsOn,
    CairoDay? Function()? endsOn,
    ListedRuleWeek? listing,
  }) => EditedGroupRuleDraft(
    today: today ?? this.today,
    rule: rule,
    mode: mode ?? this.mode,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn == null ? this.endsOn : endsOn(),
    listing: listing ?? this.listing,
    programItems: programItems,
  );

  /// Whether [item] is a program item at no more than the program's target:
  /// a member has it already.
  bool _addsNothing(RuleItem item) => programItems.any(
    (offered) => offered.key == item.key && item.target <= offered.target,
  );
}
