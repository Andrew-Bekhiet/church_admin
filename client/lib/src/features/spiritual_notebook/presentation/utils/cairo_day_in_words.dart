import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';

extension CairoDayInWords on CairoDay {
  static const String _pattern = 'd MMMM';
  static const String _locale = 'ar_EG';

  /// «٣ ديسمبر».
  String get dayAndMonth =>
      DateFormat(_pattern, _locale).format(DateTime.utc(year, month, day));
}
