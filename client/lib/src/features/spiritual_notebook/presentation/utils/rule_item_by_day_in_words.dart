import 'dart:math';

import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/core_weekday.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item_by_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/weekday_set.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/notebook_item_catalog.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_by_day_in_words.dart';
import 'package:collection/collection.dart';

extension RuleItemByDayInWords on RuleItemByDay {
  String daysIn(Translations texts) {
    final namedSet = WeekdaySet.values.firstWhereOrNull(
      (set) => const SetEquality<CoreWeekday>().equals(days, set.days),
    );

    return namedSet == null
        ? days
              .map((day) => texts.notebook.weekdayShort(weekday: day))
              .join(texts.notebook.listSeparator)
        : texts.notebook.weekdays(weekdays: namedSet);
  }

  /// One number, or the least and the most when it differs by day.
  String targetIn(Translations texts) => switch (commonTarget) {
    final target? => target.inArabicDigits,
    null => texts.notebookRules.item.targetRange(
      least: targets.reduce(min),
      most: targets.reduce(max),
    ),
  };

  /// Each of its targets with the days that have it.
  List<String> targetsWithDaysIn(Translations texts) => [
    for (final part in splitByNonNull((item) => item.target))
      '${part.targetIn(texts)}: ${part.daysIn(texts)}',
  ];

  /// What its target counts, said of the most when it differs by day.
  String? unitIn(Translations texts) =>
      NotebookItemCatalog.unitFor(texts, key, count: targets.reduce(max));
}
