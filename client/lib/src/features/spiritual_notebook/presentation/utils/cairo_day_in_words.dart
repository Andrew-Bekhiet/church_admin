import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/cairo_day.dart';
import 'package:intl/intl.dart';

extension CairoDayInWords on CairoDay {
  static const String _pattern = 'd MMMM';
  static const String _locale = 'ar_EG';

  /// «٣ ديسمبر».
  String get dayAndMonth =>
      DateFormat(_pattern, _locale).format(DateTime.utc(year, month, day));

  String dayNameAndMonthFrom(CairoDay today) =>
      year == today.year ? dayNameAndMonth : dayNameMonthAndYear;

  String ruleEndBeforeChapterFrom(CairoDay today) =>
      t.notebookVerses.split.ruleEndsFirst(day: dayInWordsFrom(today));

  String inWordsFrom(CairoDay today) => switch (daysSince(today)) {
    0 => t.notebook.day.today,
    1 => t.notebook.day.tomorrow,
    _ => dayInWordsFrom(today),
  };

  String get dayNameAndMonth => DateFormat(
    'EEEE $_pattern',
    _locale,
  ).format(DateTime.utc(year, month, day));

  String get dayNameMonthAndYear => DateFormat(
    'EEEE $_pattern y',
    _locale,
  ).format(DateTime.utc(year, month, day));

  String get monthAndYear =>
      DateFormat('MMMM y', _locale).format(DateTime.utc(year, month, day));

  /// «٣ ديسمبر», with its year when that is not [today]'s.
  String dayInWordsFrom(CairoDay today) => year == today.year
      ? dayAndMonth
      : DateFormat(
          '$_pattern y',
          _locale,
        ).format(DateTime.utc(year, month, day));
}
