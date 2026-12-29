import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';

extension RequestsInWords on int {
  /// This many requests, at least one.
  String get requestsInWords => Intl.plural(
    this,
    one: 'طلب واحد',
    two: 'طلبين',
    few: '$inArabicDigits طلبات',
    other: '$inArabicDigits طلب',
    locale: 'ar_EG',
  );
}
