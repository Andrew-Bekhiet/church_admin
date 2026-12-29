import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_cohort.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_entry.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_entry_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_by_day_in_words.dart';

extension HeldRuleEntryInWords on HeldRuleEntry {
  /// The daily number, or each number with its days where they differ; none
  /// for an item only done or not done, or a reading that is the same each day.
  List<String> targetsIn(Translations texts) => switch (held.commonTarget) {
    _ when item.isCheck => const [],
    null => held.targetsWithDaysIn(texts),
    _ when item.reading != null => const [],
    _ => ['×${held.targetIn(texts)}'],
  };

  /// None where [targetsIn] already names the days.
  String? daysBesideTargetsIn(Translations texts) =>
      held.commonTarget == null ? null : daysIn(texts);

  String lockedIn(
    Translations texts, {
    Iterable<CoreCohort> known = const [],
  }) => [
    for (final source in sourcesIn(texts, known: known)) source.label,
    texts.notebookRules.item.changedThere,
  ].join('. ');
}
