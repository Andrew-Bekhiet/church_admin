import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// A class's or service's rule as it is being written: its kind, who it is
/// for, its dates and its items on each weekday.
sealed class GroupRuleDraft extends Equatable {
  static const int daysPerWeek = 7;

  final CairoDay today;
  final GroupRuleMode mode;

  /// A new rule's first day, or the day an edit takes over.
  final CairoDay startsOn;

  /// The last day; none while the rule stays open.
  final CairoDay? endsOn;

  /// What the rule lists, each item once; [weekdays] says which days have
  /// it.
  final List<RuleItem> items;

  /// The seven weekdays, Sunday first.
  final List<RuleWeekday> weekdays;

  /// The program items the rule may hold: what a full rule starts from.
  final List<RuleItem> programItems;

  List<GroupAudience> get audiences;

  /// The first day it may start.
  CairoDay get earliestStart;

  /// The program items it does not list yet.
  List<RuleItem> get programItemsToAdd => _programItemsMissingFrom(items);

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
    items,
    weekdays,
    programItems,
  ];

  const GroupRuleDraft({
    required this.today,
    required this.mode,
    required this.startsOn,
    required this.items,
    required this.weekdays,
    required this.programItems,
    this.endsOn,
  });

  /// The same draft turned into [mode], with the items that kind starts from.
  GroupRuleDraft withMode(GroupRuleMode mode);

  /// [endsOn] is a function so that the last day can be taken off:
  /// `endsOn: () => null`.
  GroupRuleDraft copyWith({
    GroupRuleMode? mode,
    CairoDay? startsOn,
    CairoDay? Function()? endsOn,
    List<RuleItem>? items,
    List<RuleWeekday>? weekdays,
  });

  bool _isProgramItem(RuleItem item) =>
      programItems.any((offered) => offered.key == item.key);

  List<RuleItem> _programItemsMissingFrom(List<RuleItem> held) => programItems
      .whereNot((offered) => held.any((item) => item.key == offered.key))
      .toList();

  /// [weekdays] with the items of each day put through [change].
  List<RuleWeekday> _eachDay(
    List<RuleItem> Function(List<RuleItem> items) change,
  ) => [
    for (final day in weekdays)
      RuleWeekday(weekday: day.weekday, items: change(day.items)),
  ];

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
    required super.items,
    required super.weekdays,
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
         items: const [],
         weekdays: [
           for (int day = 0; day < GroupRuleDraft.daysPerWeek; day++)
             RuleWeekday(weekday: day, items: const []),
         ],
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
      items: _ownItems(items),
      weekdays: _eachDay(_ownItems),
    ),
    GroupRuleMode.replace => copyWith(
      mode: mode,
      items: [...programItems, ..._ownItems(items)],
      weekdays: _eachDay((items) => [...programItems, ..._ownItems(items)]),
    ),
  };

  @override
  NewGroupRuleDraft copyWith({
    GroupRuleMode? mode,
    List<GroupAudience>? audiences,
    CairoDay? startsOn,
    CairoDay? Function()? endsOn,
    List<RuleItem>? items,
    List<RuleWeekday>? weekdays,
  }) => NewGroupRuleDraft(
    today: today,
    mode: mode ?? this.mode,
    audiences: audiences ?? this.audiences,
    canChooseAudience: canChooseAudience,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn == null ? this.endsOn : endsOn(),
    items: items ?? this.items,
    weekdays: weekdays ?? this.weekdays,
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
    required super.items,
    required super.weekdays,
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
    final weekdays = [
      for (int day = 0; day < GroupRuleDraft.daysPerWeek; day++)
        RuleWeekday(
          weekday: day,
          items:
              version.weekdays
                  .firstWhereOrNull((weekday) => weekday.weekday == day)
                  ?.items ??
              const [],
        ),
    ];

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
      items: EqualitySet<RuleItem>.from(
        EqualityBy<RuleItem, String>((item) => item.key),
        weekdays.expand((day) => day.items),
      ).toList(),
      weekdays: weekdays,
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
        final weekdays = _eachDay(
          (items) => items.whereNot(_addsNothing).toList(),
        );

        return copyWith(
          mode: mode,
          items: [
            for (final item in items)
              if (!_isProgramItem(item) ||
                  weekdays.any(
                    (day) => day.items.any((held) => held.key == item.key),
                  ))
                item,
          ],
          weekdays: weekdays,
        );

      case GroupRuleMode.replace:
        return copyWith(
          mode: mode,
          items: [...items, ..._programItemsMissingFrom(items)],
          weekdays: _eachDay(
            (items) => [...items, ..._programItemsMissingFrom(items)],
          ),
        );
    }
  }

  @override
  EditedGroupRuleDraft copyWith({
    GroupRuleMode? mode,
    CairoDay? startsOn,
    CairoDay? Function()? endsOn,
    List<RuleItem>? items,
    List<RuleWeekday>? weekdays,
  }) => EditedGroupRuleDraft(
    today: today,
    rule: rule,
    mode: mode ?? this.mode,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn == null ? this.endsOn : endsOn(),
    items: items ?? this.items,
    weekdays: weekdays ?? this.weekdays,
    programItems: programItems,
  );

  /// Whether [item] is a program item at no more than the program's target:
  /// a member has it already.
  bool _addsNothing(RuleItem item) => programItems.any(
    (offered) => offered.key == item.key && item.target <= offered.target,
  );
}
