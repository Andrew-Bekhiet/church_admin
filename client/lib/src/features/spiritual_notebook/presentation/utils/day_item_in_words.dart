import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/day_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_source.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/day_verses_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/item_source_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/reading_spec_in_words.dart';

extension DayItemInWords on DayItem {
  /// What it is called: a free item's title, a reading's book and the day's
  /// chapters («أعمال الرسل ٣»), else the program's name for it.
  String nameIn(Translations texts) =>
      title ??
      reading?.dayIn(texts) ??
      verses?.passageIn(texts) ??
      NotebookItemCatalog.labelFor(texts, key);

  /// Who put it in the day when a class's or service's rule did («من
  /// أبونا»); none for an item of his own or the default rule.
  String? cohortSourceBriefIn(Translations texts) => switch (source) {
    final source? when source.kind == RuleSource.cohort => source.briefIn(
      texts,
    ),
    _ => null,
  };

  /// [nameIn], with the program's short name where a button is narrow.
  String shortNameIn(Translations texts) =>
      title ??
      reading?.dayIn(texts) ??
      verses?.passageIn(texts) ??
      NotebookItemCatalog.shortLabelFor(texts, key);

  /// What a class's or service's rule did to its target («زوّده قانون فصل
  /// رابعة لـ ٩»); none when no rule raised it. [known] are the cohorts the
  /// app holds.
  String? raisedIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) => raisedBy?.raisedToIn(texts, target, known: known);
}
