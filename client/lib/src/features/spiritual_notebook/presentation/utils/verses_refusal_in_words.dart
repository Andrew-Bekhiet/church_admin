import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/dated_verses_window.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_week.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/verses_refusal.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/rule_item_in_words.dart';

extension VersesRefusalInWords on VersesRefusal {
  String inWords(RuleWeek week, {required String where}) {
    final name =
        week.itemWith(itemKey)?.whole.nameInRuleIn(t) ??
        t.notebookVerses.refused.unnamedItem;
    final today = CairoDay.today();
    final lead = switch (date) {
      final date? => t.notebookVerses.refused.onDay(
        item: name,
        day: date.dayNameAndMonthFrom(today),
      ),
      null => name,
    };
    final start = ruleStart?.dayInWordsFrom(today) ?? '';

    return switch (this) {
      VersesRefusal(reason: .missingVerse, verse: final number?) =>
        t.notebookVerses.refused.missingVerse(item: lead, verse: number),
      VersesRefusal(
        reason: .joinedVerse,
        verse: final number?,
        verseInstead: final instead?,
      ) =>
        t.notebookVerses.refused.joinedVerse(
          item: lead,
          verse: number,
          instead: instead,
        ),
      VersesRefusal(reason: .dateBeforeRule) =>
        t.notebookVerses.refused.dateBeforeRule(item: lead, start: start),
      VersesRefusal(reason: .startsAfterRule) =>
        t.notebookVerses.refused.startsAfterRule(item: lead, start: start),
      VersesRefusal(reason: .tooManyDates) =>
        t.notebookVerses.refused.tooManyDates(
          item: lead,
          max: DatedVersesWindow.maxDates,
        ),
      VersesRefusal(reason: .notAllowed) => t.notebookVerses.refused.notAllowed(
        item: lead,
        where: where,
      ),
      VersesRefusal() => t.notebookVerses.refused.other(item: lead),
    };
  }
}
