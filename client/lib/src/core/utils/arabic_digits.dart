import 'package:intl/intl.dart';

extension ArabicDigits on int {
  static final NumberFormat _format = NumberFormat('#', 'ar_EG');

  String get inArabicDigits => _format.format(this);
}
