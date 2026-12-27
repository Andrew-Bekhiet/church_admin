import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/reading_spec_in_words.dart';

extension RuleItemInWords on RuleItem {
  /// What it is called: a free item's title, a reading's book, else the
  /// program's name for it.
  String nameIn(Translations texts) =>
      title ??
      reading?.bookName ??
      reading?.book ??
      NotebookItemCatalog.labelFor(texts, key);

  /// Its name, and a reading's chapters per day in brackets («أعمال الرسل
  /// (إصحاح في اليوم)»), so a list of items parted by commas reads it as one
  /// item. No «·»: next to «٣ إصحاحات» it reads as «٠».
  String summaryIn(Translations texts) => switch (reading) {
    null => nameIn(texts),
    _ => '${nameIn(texts)} (${_chaptersPerDayIn(texts)})',
  };

  /// What its name leaves out: a reading's chapters and how many a day
  /// («من إصحاح ١ لحد ٢٨، إصحاح في اليوم»), or «بند حر» for a free item.
  String? detailIn(Translations texts) => switch ((reading, title)) {
    (final reading?, _) => texts.notebookRules.item.detail(
      chapters: reading.chaptersIn(texts),
      perDay: _chaptersPerDayIn(texts),
    ),
    (null, final String _) => texts.notebookRules.item.free,
    _ => null,
  };

  /// Where it comes from when a class's or service's rule put it there
  /// («من قانون فصل رابعة، حطّه بيشوي»); none for an item of his own or the
  /// default rule, which the rule's header names. [known] are the cohorts
  /// the app holds.
  String? cohortSourceIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) => switch (source) {
    final source? when source.kind == RuleSource.cohort => source.lineIn(
      texts,
      known: known,
    ),
    _ => null,
  };

  /// What a class's or service's rule did to its target («زوّده قانون فصل
  /// رابعة لـ ٩»); none when no rule raised it. [known] are the cohorts the
  /// app holds.
  String? raisedIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) => raisedBy?.raisedToIn(texts, target: target, known: known);

  String _chaptersPerDayIn(Translations texts) =>
      texts.notebookRules.item.chaptersPerDay(count: target);
}
