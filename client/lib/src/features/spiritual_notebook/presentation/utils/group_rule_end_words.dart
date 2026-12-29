import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/group_rule.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';

extension GroupRuleEndWords on GroupRule {
  String endInWords(
    CairoDay lastDay, {
    required CairoDay today,
    bool keepsAnswers = false,
  }) {
    final pastStays = keepsAnswers
        ? t.notebookRules.endDialog.pastAndAnswersStay
        : t.notebookRules.endDialog.pastStays;

    return switch (CairoDay.tryParseWire(startsOn)) {
      final start? when start.daysSince(today) > 0 =>
        lastDay == start
            ? t.notebookRules.endDialog.runsOneDay(
                day: start.dayInWordsFrom(today),
              )
            : t.notebookRules.endDialog.runsUntil(
                start: start.dayInWordsFrom(today),
                end: lastDay.dayInWordsFrom(today),
              ),
      _ when lastDay == today => t.notebookRules.endDialog.endsToday(
        past: pastStays,
      ),
      _ => t.notebookRules.endDialog.endsOn(
        day: lastDay.dayInWordsFrom(today),
        past: pastStays,
      ),
    };
  }
}
