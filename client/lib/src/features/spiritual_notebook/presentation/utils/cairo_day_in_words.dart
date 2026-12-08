import 'package:church_admin/church_admin.dart';

extension CairoDayInWords on CairoDay {
  static const List<String> _months = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  /// «٣ ديسمبر».
  String get dayAndMonth => '${day.inArabicDigits} ${_months[month - 1]}';
}
