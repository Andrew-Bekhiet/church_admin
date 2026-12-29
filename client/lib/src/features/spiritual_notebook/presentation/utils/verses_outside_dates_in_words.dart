import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_outside_dates.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';

extension VersesOutsideDatesInWords on VersesOutsideDates {
  /// Only a new rule's first day is the rule's own; elsewhere it is the day
  /// the change starts.
  String inWordsFrom(CairoDay today, {required bool isNewRule}) {
    final (bound, change) = switch ((isAfterEnd, isNewRule)) {
      (true, _) => (
        t.notebookVerses.outsideDates.afterLastDay,
        t.notebookVerses.outsideDates.lastDay,
      ),
      (false, true) => (
        t.notebookVerses.outsideDates.beforeFirstDay,
        t.notebookVerses.outsideDates.firstDay,
      ),
      (false, false) => (
        t.notebookVerses.outsideDates.beforeChangeStarts,
        t.notebookVerses.outsideDates.startDay,
      ),
    };

    return t.notebookVerses.outsideDates.message(
      item: item.nameInRuleIn(t),
      day: date.dayInWordsFrom(today),
      bound: bound,
      change: change,
    );
  }
}
