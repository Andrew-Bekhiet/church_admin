import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/left_to_right_text.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_view.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';

extension RuleViewInWords on RuleView {
  /// Who set it and from which day («حطّه أبونا مينا · من يوم: …»). A rule of
  /// the program reads «من البرنامج». An account the Core cannot name names
  /// no one: his own rule ([ownRule]) then reads «شخصي», as the own-profile
  /// route never names the account in `set_by`; a member's rule shows only
  /// the day.
  String setByIn(Translations texts, {required bool ownRule}) => [
    ?switch (this) {
      RuleView(:final setByName?) => texts.notebookRules.origin.setBy(
        name: setByName,
      ),
      RuleView(setByKind: 'program') => texts.notebookRules.setBy.program,
      _ when ownRule => texts.notebookRules.setBy.personal,
      _ => null,
    },
    if (effectiveDate case final date?)
      texts.notebookRules.setBy.since(date: date.leftToRightDate),
  ].join(' · ');

  /// What saving a rule of his own does while a class's or service's
  /// `replace` rule is his full rule («قانون فصل رابعة هو اللي ماشي
  /// دلوقتي. …»); none otherwise. [known] are the cohorts the app holds.
  String? ownRuleTakesOverIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) => switch (fullRuleSource?.ruleNameIn(texts, known: known)) {
    final rule? => texts.notebookRules.summary.ownRuleTakesOver(rule: rule),
    null => null,
  };

  /// Where his full rule comes from, who set it, and how many items are
  /// added on top («من قانون فصل رابعة، و٣ بنود زيادة»). [known] are the
  /// cohorts the app holds, which say whether a cohort is a class or a
  /// service. Commas part them: a «·» next to the count reads as «٠».
  String summaryIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) => [
    fullRuleSource?.lineIn(texts, known: known) ??
        texts.notebookRules.source(source: source),
    if (addedItemsCount case final count when count > 0)
      texts.notebookRules.summary.addedItems(count: count),
  ].join(texts.notebook.listSeparator);
}
