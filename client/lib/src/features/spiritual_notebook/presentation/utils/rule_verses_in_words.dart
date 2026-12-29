import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_verses.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/cairo_day_in_words.dart';
import 'package:collection/collection.dart';
import 'package:intl/intl.dart';

extension RuleVersesInWords on RuleVerses {
  static const String _locale = 'ar_EG';

  /// How much is read and until when, or the next date chosen.
  String? detailFrom(CairoDay today, {CairoDay? endsOn}) => switch (this) {
    final SplitVerses split => _paceOf(split, today, endsOn: endsOn),
    final DatedVerses dated => _nextDateOf(dated, today),
    UnknownVerses() => null,
  };

  String _paceOf(SplitVerses split, CairoDay today, {CairoDay? endsOn}) {
    final pace = Intl.plural(
      split.perDay,
      one: 'آية في اليوم',
      two: 'آيتين في اليوم',
      few: '${split.perDay.inArabicDigits} آيات في اليوم',
      other: '${split.perDay.inArabicDigits} آية في اليوم',
      locale: _locale,
    );

    return switch (CairoDay.tryParseWire(split.lastDay)) {
      final last? when endsOn != null && last.daysSince(endsOn) > 0 =>
        '$pace، ${endsOn.ruleEndBeforeChapterFrom(today)}',
      final last? => '$pace، لحد ${last.dayInWordsFrom(today)}',
      null => pace,
    };
  }

  String? _nextDateOf(DatedVerses dated, CairoDay today) {
    if (dated.days.isEmpty) return null;
    final count = Intl.plural(
      dated.days.length,
      one: 'يوم واحد',
      two: 'يومين',
      few: '${dated.days.length.inArabicDigits} أيام',
      other: '${dated.days.length.inArabicDigits} يوم',
      locale: _locale,
    );
    final next = dated.days
        .map((passage) => CairoDay.tryParseWire(passage.date))
        .nonNulls
        .where((day) => day.daysSince(today) >= 0)
        .sortedBy<num>((day) => day.daysSince(today))
        .firstOrNull;

    return next == null
        ? '$count، مفيش أيام جاية'
        : '$count، الجاي ${next.dayInWordsFrom(today)}';
  }
}
