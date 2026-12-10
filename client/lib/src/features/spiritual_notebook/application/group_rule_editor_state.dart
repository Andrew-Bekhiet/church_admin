import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

/// A class's or service's rule as it is being written: its kind, who it is
/// for, its days and its items on each weekday.
class GroupRuleEditorState extends Equatable {
  static const int daysPerWeek = 7;

  final CairoDay today;

  /// The rule being edited; none while writing a new one.
  final GroupRule? rule;
  final GroupRuleMode mode;
  final List<GroupAudience> audiences;

  /// Whether «لمين» is asked: a new rule on a service, by the priest.
  final bool canChooseAudience;

  /// A new rule's first day, or the day an edit takes over.
  final CairoDay startsOn;

  /// The last day; none while the rule stays open.
  final CairoDay? endsOn;

  /// What the editor lists, each item once; [weekdays] says which days have
  /// it.
  final List<RuleItem> items;

  /// The seven weekdays, Sunday first.
  final List<RuleWeekday> weekdays;

  /// The stage's program items: what «قانون كامل» starts from and «بند من
  /// القانون» offers.
  final List<RuleItem> programItems;

  /// The books a reading can take, once read.
  final List<BibleBook>? books;
  final bool isLoadingBooks;
  final CoreApiException? booksError;
  final bool isSaving;

  bool get isNew => rule == null;

  /// The kind of the version an edit opened: its own, else the rule's. None
  /// for a new rule.
  GroupRuleMode? get openedMode => switch (rule) {
    final rule? => (rule.next ?? rule.current).mode ?? rule.mode,
    null => null,
  };

  /// The first day it may start: today, or an edited rule's first day when
  /// that is later.
  CairoDay get earliestStart => switch (CairoDay.tryParseWire(rule?.startsOn)) {
    final start? when start.daysSince(today) > 0 => start,
    _ => today,
  };

  /// Whether an edit turns «زوّد بنود» into «قانون كامل»: it becomes each
  /// person's whole rule.
  bool get becomesFullRule =>
      openedMode == GroupRuleMode.add && mode == GroupRuleMode.replace;

  /// The program items «بند من القانون» can still add.
  List<RuleItem> get programItemsToAdd => programItems
      .whereNot((offered) => items.any((item) => item.key == offered.key))
      .toList();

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

  /// What an edit does to the rule's last day.
  EndsOnChange get endsOnChange => switch ((rule?.endsOn, endsOn?.wire)) {
    (final before, final after) when before == after => const KeepEndsOn(),
    (_, null) => const ClearEndsOn(),
    (_, final after?) => SetEndsOn(after),
  };

  @override
  List<Object?> get props => [
    today,
    rule,
    mode,
    audiences,
    canChooseAudience,
    startsOn,
    endsOn,
    items,
    weekdays,
    programItems,
    books,
    isLoadingBooks,
    booksError,
    isSaving,
  ];

  const GroupRuleEditorState({
    required this.today,
    required this.mode,
    required this.audiences,
    required this.startsOn,
    required this.items,
    required this.weekdays,
    required this.programItems,
    this.canChooseAudience = false,
    this.isLoadingBooks = false,
    this.isSaving = false,
    this.rule,
    this.endsOn,
    this.books,
    this.booksError,
  });

  /// The editor as it opens: on [rule] when given, else on a new rule.
  factory GroupRuleEditorState.opening({
    required CoreCohort cohort,
    required CairoDay today,
    required List<RuleItem> programItems,
    GroupRule? rule,
  }) => switch (rule) {
    null => GroupRuleEditorState.newRule(
      cohort: cohort,
      today: today,
      programItems: programItems,
    ),
    final rule => GroupRuleEditorState.editing(
      rule: rule,
      today: today,
      programItems: programItems,
    ),
  };

  /// «قانون جديد»: added items, for the cohort's own people, from [today],
  /// open and empty.
  factory GroupRuleEditorState.newRule({
    required CoreCohort cohort,
    required CairoDay today,
    required List<RuleItem> programItems,
  }) => GroupRuleEditorState(
    today: today,
    mode: GroupRuleMode.add,
    audiences: [
      if (cohort.isServantsCohort)
        GroupAudience.servants
      else
        GroupAudience.members,
    ],
    canChooseAudience:
        cohort.kind == CoreCohortKind.service && cohort.canSetServantsRule,
    startsOn: today,
    items: const [],
    weekdays: [
      for (int day = 0; day < daysPerWeek; day++)
        RuleWeekday(weekday: day, items: const []),
    ],
    programItems: programItems,
  );

  /// «تعديل»: the rule's latest version and its kind, from the day that
  /// version starts, the rule starts or today, whichever is latest.
  factory GroupRuleEditorState.editing({
    required GroupRule rule,
    required CairoDay today,
    required List<RuleItem> programItems,
  }) {
    final version = rule.next ?? rule.current;
    final weekdays = [
      for (int day = 0; day < daysPerWeek; day++)
        RuleWeekday(
          weekday: day,
          items:
              version.weekdays
                  .firstWhereOrNull((weekday) => weekday.weekday == day)
                  ?.items ??
              const [],
        ),
    ];

    return GroupRuleEditorState(
      today: today,
      rule: rule,
      mode: version.mode ?? rule.mode,
      audiences: rule.audiences,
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

  GroupRuleEditorState.from(GroupRuleEditorState state)
    : this(
        today: state.today,
        rule: state.rule,
        mode: state.mode,
        audiences: state.audiences,
        canChooseAudience: state.canChooseAudience,
        startsOn: state.startsOn,
        endsOn: state.endsOn,
        items: state.items,
        weekdays: state.weekdays,
        programItems: state.programItems,
        books: state.books,
        isLoadingBooks: state.isLoadingBooks,
        booksError: state.booksError,
        isSaving: state.isSaving,
      );

  GroupRuleEditorState copyWith({
    GroupRuleMode? mode,
    List<GroupAudience>? audiences,
    CairoDay? startsOn,
    List<RuleItem>? items,
    List<RuleWeekday>? weekdays,
    bool? isSaving,
  }) => GroupRuleEditorState(
    today: today,
    rule: rule,
    mode: mode ?? this.mode,
    audiences: audiences ?? this.audiences,
    canChooseAudience: canChooseAudience,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn,
    items: items ?? this.items,
    weekdays: weekdays ?? this.weekdays,
    programItems: programItems,
    books: books,
    isLoadingBooks: isLoadingBooks,
    booksError: booksError,
    isSaving: isSaving ?? this.isSaving,
  );

  /// The same draft ending on [endsOn], or open when it is null.
  GroupRuleEditorState withEndsOn(CairoDay? endsOn) => GroupRuleEditorState(
    today: today,
    rule: rule,
    mode: mode,
    audiences: audiences,
    canChooseAudience: canChooseAudience,
    startsOn: startsOn,
    endsOn: endsOn,
    items: items,
    weekdays: weekdays,
    programItems: programItems,
    books: books,
    isLoadingBooks: isLoadingBooks,
    booksError: booksError,
    isSaving: isSaving,
  );

  /// The same draft with the book list as it now stands.
  GroupRuleEditorState withBooks({
    bool isLoading = false,
    List<BibleBook>? books,
    CoreApiException? error,
  }) => GroupRuleEditorState(
    today: today,
    rule: rule,
    mode: mode,
    audiences: audiences,
    canChooseAudience: canChooseAudience,
    startsOn: startsOn,
    endsOn: endsOn,
    items: items,
    weekdays: weekdays,
    programItems: programItems,
    books: books ?? this.books,
    isLoadingBooks: isLoading,
    booksError: error,
    isSaving: isSaving,
  );

  /// Whether [item] is a core item: a program item the program marks core.
  /// Free items and readings never are.
  bool _isCore(RuleItem item) =>
      item.core ||
      programItems.any((offered) => offered.key == item.key && offered.core);
}

/// Saved: the editor closes with the rule the Core answered.
final class GroupRuleEditorSaved extends GroupRuleEditorState {
  final GroupRule saved;

  @override
  List<Object?> get props => [...super.props, saved];

  GroupRuleEditorSaved.from(super.state, this.saved) : super.from();
}

/// The Core did not take it; the draft stays as it was.
final class GroupRuleEditorSaveFailed extends GroupRuleEditorState {
  final CoreApiException error;

  @override
  List<Object?> get props => [...super.props, error];

  GroupRuleEditorSaveFailed.from(super.state, this.error) : super.from();
}
