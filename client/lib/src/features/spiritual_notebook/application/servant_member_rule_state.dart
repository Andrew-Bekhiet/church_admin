import 'package:church_admin/src/features/spiritual_notebook/application/bible_books_state.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_api_exception.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/member_rule_changes.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_outside_dates.dart';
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

/// A member's rule.
class ServantMemberRuleLoaded extends ServantMemberRuleState {
  final RuleView rule;

  /// Whether the servant may change the rule (`set_rule`).
  final bool canSetRule;

  final MemberRuleChanges changes;

  /// The day in Cairo as last read: when the rule was read, a first day
  /// chosen or the rule saved.
  final CairoDay today;

  final BibleBooksState bibleBooks;

  /// Why the last save of the rule failed, until the next edit or try.
  final CoreApiException? ruleSaveError;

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

  /// What answers were last written under once the change takes over.
  RuleWeek get weekBeforeChange =>
      rule.ruleFrom(firstDay == today ? today : firstDay.plusDays(-1)).ownPart;

  RuleWeek get draft => changes.edits.applyTo(savedWeek);

  VersesOutsideDates? get versesOutsideDates =>
      draft.firstVersesOutside(saved: savedWeek, startsOn: firstDay);

  bool get hasUnsavedChanges =>
      changes.startsOn != changes.savedStartsOn || draft != savedWeek;

  List<RuleEntry> get entries {
    final listed = draft.entriesAsDraftOf(
      savedWeek,
      offered: ruleOnFirstDay.offeredItems,
    );

    return changes.startsOn == changes.savedStartsOn
        ? listed
        : [for (final entry in listed) entry.withoutOldLastDay(null)];
  }

  List<RuleItem> get programItemsToAdd => [
    for (final item in ruleOnFirstDay.offeredItems)
      if (draft.itemWith(item.key) == null) item,
  ];

  @override
  List<Object?> get props => [
    rule,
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
  });

  ServantMemberRuleLoaded.from(
    ServantMemberRuleLoaded loaded, {
    CoreApiException? ruleSaveError,
  }) : this(
         rule: loaded.rule,
         canSetRule: loaded.canSetRule,
         changes: loaded.changes,
         bibleBooks: loaded.bibleBooks,
         ruleSaveError: ruleSaveError ?? loaded.ruleSaveError,
         today: loaded.today,
       );

  ServantMemberRuleLoaded copyWith({
    RuleView? rule,
    bool? canSetRule,
    BibleBooksState? bibleBooks,
    CairoDay? today,
  }) => ServantMemberRuleLoaded(
    rule: rule ?? this.rule,
    canSetRule: canSetRule ?? this.canSetRule,
    changes: changes,
    bibleBooks: bibleBooks ?? this.bibleBooks,
    ruleSaveError: ruleSaveError,
    today: today ?? this.today,
  );

  ServantMemberRuleLoaded withSavedRule(RuleView rule) =>
      copyWith(rule: rule).withChanges(changes.afterSave());

  ServantMemberRuleLoaded withoutSaveError() => withChanges(changes);

  /// With [changes], and nothing said any more about an earlier save.
  ServantMemberRuleLoaded withChanges(MemberRuleChanges changes) =>
      ServantMemberRuleLoaded(
        rule: rule,
        canSetRule: canSetRule,
        changes: changes,
        bibleBooks: bibleBooks,
        today: today,
      );

  /// The same state on [day], read now.
  ServantMemberRuleLoaded withToday(CairoDay day) => copyWith(today: day);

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

final class ServantMemberRuleSaved extends ServantMemberRuleLoaded {
  ServantMemberRuleSaved.from(super.loaded) : super.from();
}

final class ServantMemberRuleSaveBlocked extends ServantMemberRuleLoaded {
  ServantMemberRuleSaveBlocked.from(super.loaded) : super.from();

  @override
  ServantMemberRuleSaveBlocked withBooks(BibleBooksState books) =>
      ServantMemberRuleSaveBlocked.from(copyWith(bibleBooks: books));
}

final class ServantMemberRuleSaveFailed extends ServantMemberRuleLoaded {
  @override
  bool get isRefused => ruleSaveError is CoreForbiddenException;

  ServantMemberRuleSaveFailed.from(super.loaded, CoreApiException error)
    : super.from(ruleSaveError: error);
}
