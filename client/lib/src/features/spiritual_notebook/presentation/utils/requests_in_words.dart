import 'package:church_admin/church_admin.dart';

extension RequestsInWords on int {
  /// This many requests, at least one.
  String get requestsInWords => switch (this) {
    1 => 'طلب واحد',
    2 => 'طلبين',
    <= 10 => '$inArabicDigits طلبات',
    _ => '$inArabicDigits طلب',
  };
}
