import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:collection/collection.dart';

extension RuleVersesInWords on RuleVerses {
  /// How much is read and until when, or the next date chosen.
  String? detailFrom(CairoDay today, {CairoDay? endsOn}) => switch (this) {
    final SplitVerses split => _paceOf(split, today, endsOn: endsOn),
    final DatedVerses dated => _nextDateOf(dated, today),
    UnknownVerses() => null,
  };

  String _paceOf(SplitVerses split, CairoDay today, {CairoDay? endsOn}) {
    final pace = t.notebookVerses.split.pace(count: split.perDay);

    return switch (CairoDay.tryParseWire(split.lastDay)) {
      final last? when endsOn != null && last.daysSince(endsOn) > 0 =>
        t.notebookVerses.split.paceRuleEndsFirst(
          pace: pace,
          ruleEnd: endsOn.ruleEndBeforeChapterFrom(today),
        ),
      final last? => t.notebookVerses.split.paceUntil(
        pace: pace,
        day: last.dayInWordsFrom(today),
      ),
      null => pace,
    };
  }

  String? _nextDateOf(DatedVerses dated, CairoDay today) {
    if (dated.days.isEmpty) return null;
    final count = t.notebookVerses.dated.count(count: dated.days.length);
    final next = dated.days
        .map((passage) => CairoDay.tryParseWire(passage.date))
        .nonNulls
        .where((day) => day.daysSince(today) >= 0)
        .sortedBy<num>((day) => day.daysSince(today))
        .firstOrNull;

    return next == null
        ? t.notebookVerses.dated.noneToCome(count: count)
        : t.notebookVerses.dated.next(
            count: count,
            day: next.dayInWordsFrom(today),
          );
  }
}
