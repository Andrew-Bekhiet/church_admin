import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

sealed class ServantMemberRuleState extends Equatable {
  /// Whether the Core said the servant may not.
  bool get isRefused => false;

  const ServantMemberRuleState();
}

final class ServantMemberRuleLoading extends ServantMemberRuleState {
  @override
  List<Object?> get props => [];

  const ServantMemberRuleLoading();
}

/// Follow-up is off (`spiritual_notebook_supervision`): «قريبا», and nothing
/// was asked of the Core.
final class ServantMemberRuleComingSoon extends ServantMemberRuleState {
  @override
  List<Object?> get props => [];

  const ServantMemberRuleComingSoon();
}

final class ServantMemberRuleLoadFailed extends ServantMemberRuleState {
  final CoreApiException error;

  @override
  bool get isRefused => error is CoreForbiddenException;

  @override
  List<Object?> get props => [error];

  const ServantMemberRuleLoadFailed(this.error);
}

/// A member's rule and level.
class ServantMemberRuleLoaded extends ServantMemberRuleState {
  final RuleView rule;

  /// The level and part saved on this screen; reading the rule gives none.
  final int? level;
  final int? part;

  /// Whether the servant may change the rule and the level (`set_rule`).
  final bool canSetRule;

  final MemberRuleChanges changes;

  /// The day in Cairo as last read: when the rule was read, a first day
  /// chosen or the rule saved.
  final CairoDay today;

  final BibleBooksState bibleBooks;

  /// Why the last save of the rule failed, until the next edit or try.
  final CoreApiException? ruleSaveError;

  LevelChoice? get levelChoice => switch ((level, part)) {
    (final level?, final part?) => LevelChoice(level: level, part: part),
    _ => null,
  };

  /// The chosen first day, else today.
  CairoDay get firstDay => changes.firstDayFrom(today);

  /// The day the coming rule starts, when the draft stands on it.
  CairoDay? get comingRuleSince => rule.comingRuleSince(firstDay);

  /// The rule in force on the chosen first day.
  RuleView get ruleOnFirstDay => rule.ruleFrom(firstDay);

  /// The latest first day that may be chosen: the coming rule's. None when no
  /// rule is coming. A day past it could overwrite a rule the Core does not
  /// send.
  CairoDay? get latestStart =>
      switch (CairoDay.tryParseWire(rule.upcoming?.effectiveDate)) {
        final day? when day.daysSince(today) > 0 => day,
        _ => null,
      };

  /// His own rule as the Core has it from the chosen first day: what classes'
  /// and services' rules add is not in it.
  RuleWeek get savedWeek => ruleOnFirstDay.ownPart;

  RuleWeek get draft => changes.edits.applyTo(savedWeek);

  bool get hasUnsavedChanges =>
      changes.startsOn != changes.savedStartsOn || draft != savedWeek;

  List<RuleEntry> get entries =>
      draft.entriesAsDraftOf(savedWeek, offered: ruleOnFirstDay.offeredItems);

  List<RuleItem> get programItemsToAdd => [
    for (final item in ruleOnFirstDay.offeredItems)
      if (draft.itemWith(item.key) == null) item,
  ];

  @override
  List<Object?> get props => [
    rule,
    level,
    part,
    canSetRule,
    changes,
    bibleBooks,
    ruleSaveError,
    today,
  ];

  const ServantMemberRuleLoaded({
    required this.rule,
    required this.canSetRule,
    required this.today,
    this.changes = const MemberRuleChanges(),
    this.bibleBooks = const BibleBooksNotAsked(),
    this.ruleSaveError,
    this.level,
    this.part,
  });

  ServantMemberRuleLoaded.from(
    ServantMemberRuleLoaded loaded, {
    CoreApiException? ruleSaveError,
  }) : this(
         rule: loaded.rule,
         level: loaded.level,
         part: loaded.part,
         canSetRule: loaded.canSetRule,
         changes: loaded.changes,
         bibleBooks: loaded.bibleBooks,
         ruleSaveError: ruleSaveError ?? loaded.ruleSaveError,
         today: loaded.today,
       );

  ServantMemberRuleLoaded copyWith({
    RuleView? rule,
    int? level,
    int? part,
    bool? canSetRule,
    BibleBooksState? bibleBooks,
    CairoDay? today,
  }) => ServantMemberRuleLoaded(
    rule: rule ?? this.rule,
    level: level ?? this.level,
    part: part ?? this.part,
    canSetRule: canSetRule ?? this.canSetRule,
    changes: changes,
    bibleBooks: bibleBooks ?? this.bibleBooks,
    ruleSaveError: ruleSaveError,
    today: today ?? this.today,
  );

  ServantMemberRuleLoaded withSavedRule(RuleView rule) =>
      copyWith(rule: rule).withChanges(changes.saved());

  ServantMemberRuleLoaded withoutSaveError() => withChanges(changes);

  /// With [changes], and nothing said any more about an earlier save.
  ServantMemberRuleLoaded withChanges(MemberRuleChanges changes) =>
      ServantMemberRuleLoaded(
        rule: rule,
        level: level,
        part: part,
        canSetRule: canSetRule,
        changes: changes,
        bibleBooks: bibleBooks,
        today: today,
      );

  /// The same state on [day], read now.
  ServantMemberRuleLoaded seenOn(CairoDay day) => copyWith(today: day);

  ServantMemberRuleLoaded withoutEditing() =>
      withChanges(const MemberRuleChanges()).copyWith(canSetRule: false);

  ServantMemberRuleLoaded withBooks(BibleBooksState books) =>
      copyWith(bibleBooks: books);
}

/// A save is on its way: every change waits for it.
sealed class ServantMemberRuleWriting extends ServantMemberRuleLoaded {
  ServantMemberRuleWriting.from(super.loaded) : super.from();

  /// Still on its way: books that arrive meanwhile do not end it.
  @override
  ServantMemberRuleWriting withBooks(BibleBooksState books);
}

final class ServantMemberRuleSaving extends ServantMemberRuleWriting {
  ServantMemberRuleSaving.from(super.loaded) : super.from();

  @override
  ServantMemberRuleSaving withBooks(BibleBooksState books) =>
      ServantMemberRuleSaving.from(copyWith(bibleBooks: books));
}

final class ServantMemberRuleLevelSaving extends ServantMemberRuleWriting {
  ServantMemberRuleLevelSaving.from(super.loaded) : super.from();

  @override
  ServantMemberRuleLevelSaving withBooks(BibleBooksState books) =>
      ServantMemberRuleLevelSaving.from(copyWith(bibleBooks: books));
}

final class ServantMemberRuleSaved extends ServantMemberRuleLoaded {
  ServantMemberRuleSaved.from(super.loaded) : super.from();
}

/// The new level and part start on [levelSince].
final class ServantMemberRuleLevelSaved extends ServantMemberRuleLoaded {
  final String levelSince;

  @override
  List<Object?> get props => [...super.props, levelSince];

  ServantMemberRuleLevelSaved.from(super.loaded, this.levelSince)
    : super.from();
}

final class ServantMemberRuleSaveFailed extends ServantMemberRuleLoaded {
  @override
  bool get isRefused => ruleSaveError is CoreForbiddenException;

  ServantMemberRuleSaveFailed.from(super.loaded, CoreApiException error)
    : super.from(ruleSaveError: error);
}

final class ServantMemberRuleLevelSaveFailed extends ServantMemberRuleLoaded {
  final CoreApiException error;

  @override
  bool get isRefused => error is CoreForbiddenException;

  @override
  List<Object?> get props => [...super.props, error];

  ServantMemberRuleLevelSaveFailed.from(super.loaded, this.error)
    : super.from();
}
