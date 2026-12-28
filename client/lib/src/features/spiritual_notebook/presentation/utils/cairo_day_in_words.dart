import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';

extension CairoDayInWords on CairoDay {
  static const String _pattern = 'd MMMM';
  static const String _locale = 'ar_EG';

  /// «٣ ديسمبر».
  String get dayAndMonth =>
      DateFormat(_pattern, _locale).format(DateTime.utc(year, month, day));

  /// «٣ ديسمبر», with its year when that is not [today]'s.
  String dayInWordsFrom(CairoDay today) => year == today.year
      ? dayAndMonth
      : DateFormat(
          '$_pattern y',
          _locale,
        ).format(DateTime.utc(year, month, day));
}
