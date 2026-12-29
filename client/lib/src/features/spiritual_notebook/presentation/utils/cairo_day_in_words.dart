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
      'القانون هيخلص يوم ${dayInWordsFrom(today)}، قبل ما الإصحاح يخلص';

  String inWordsFrom(CairoDay today) => switch (daysSince(today)) {
    0 => 'النهارده',
    1 => 'بكرة',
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
