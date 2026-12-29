import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/reading_spec_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_entry_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_by_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';

extension RuleEntryInWords on RuleEntry {
  /// Under a number, what the number counts.
  String tileCaptionIn(Translations texts) => switch (this) {
    HeldRuleEntry(:final held) when !item.isCheck =>
      held.unitIn(texts) ?? item.tileNameIn(texts),
    _ => item.tileNameIn(texts),
  };

  /// None for an item that is only done or not done.
  String? numberIn(Translations texts) => switch (this) {
    HeldRuleEntry(:final held) when !item.isCheck => held.targetIn(texts),
    _ => null,
  };

  /// None once a day is picked: every entry is of that day.
  String? daysIn(Translations texts) => switch (this) {
    HeldRuleEntry(isOfOneDay: false, :final held) => held.daysIn(texts),
    _ => null,
  };

  /// A reading's chapters and how many a day; none for any other item. Where
  /// its days differ in it, no number of chapters a day.
  String? readingIn(Translations texts) => switch ((this, item.reading)) {
    (_, null) => null,
    (HeldRuleEntry(:final held), final reading?)
        when held.commonTarget == null =>
      texts.notebookRules.item.differingChaptersPerDay(
        chapters: reading.chaptersIn(texts),
      ),
    _ => item.detailIn(texts),
  };

  /// Each rule it comes from once. Where its days differ in it, only the
  /// classes' and services' rules, each with its days.
  List<RuleEntrySource> sourcesIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
    bool toItsWriter = false,
  }) => switch (this) {
    HeldRuleEntry(:final held) => [
      for (final part in held.splitByNonNull((item) => item.source))
        if (part.onFirstDay.source case final source?)
          if (source.tagIn(texts, known: known, toItsWriter: toItsWriter)
              case final words?)
            if (held._daysOf(part, texts) case final days?) ...[
              if (source.kind == RuleSource.cohort)
                RuleEntrySource(words, daysInWords: days),
            ] else
              RuleEntrySource(words),
    ],
    OfferedRuleEntry() => const [],
  };

  /// Each raise once, with its days when others have none or another one.
  List<String> raisesIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) => switch (this) {
    HeldRuleEntry(:final held) => [
      for (final raised in held.splitByNonNull(
        (item) => switch (item.raisedBy) {
          final rule? => (rule, item.target),
          null => null,
        },
      ))
        if (raised.onFirstDay.raisedIn(texts, known: known) case final words?)
          switch (held._daysOf(raised, texts)) {
            final days? => '$words: $days',
            null => words,
          },
    ],
    OfferedRuleEntry() => const [],
  };
}

extension on RuleItemByDay {
  // None when [part] is on all its days.
  String? _daysOf(RuleItemByDay part, Translations texts) =>
      part.days.length == days.length ? null : part.daysIn(texts);
}
