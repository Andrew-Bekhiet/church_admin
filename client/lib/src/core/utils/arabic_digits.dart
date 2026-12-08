import 'package:intl/intl.dart';

extension ArabicDigits on int {
  static final NumberFormat _format = NumberFormat('#', 'ar_EG');

  String get inArabicDigits => _format.format(this);
}

/// A time or a day from the server («20:00», «2026-12-07») in Arabic-Indic
/// digits, as [ArabicDigits] writes a count.
extension ArabicDigitsInText on String {
  static const int _latinZero = 0x30;
  static const int _latinNine = 0x39;
  static const int _arabicIndicZero = 0x0660;

  String get withArabicDigits => String.fromCharCodes([
    for (final unit in codeUnits)
      if (unit >= _latinZero && unit <= _latinNine)
        unit - _latinZero + _arabicIndicZero
      else
        unit,
  ]);
}
