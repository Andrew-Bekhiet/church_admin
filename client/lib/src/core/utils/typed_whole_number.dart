import 'package:intl/intl.dart';

/// A whole number typed on a phone, read by [NumberFormat] in the digits its
/// keyboard types: Latin («320»), or on a phone set to Arabic, Arabic-Indic
/// («٣٢٠») or Persian («۳۲۰»).
extension TypedWholeNumber on String {
  static final List<NumberFormat> _formats = [
    for (final locale in ['en', 'ar_EG', 'fa']) NumberFormat('#', locale),
  ];

  /// The number typed; null when it is not a whole number written in one of
  /// these digits alone.
  int? get asTypedWholeNumber {
    final typed = trim();
    for (final format in _formats) {
      if (format.tryParse(typed) case final number?) {
        return number.isFinite && number == number.truncate()
            ? number.toInt()
            : null;
      }
    }

    return null;
  }

  /// The number typed when it is from 1 to [last].
  int? asTypedWholeNumberUpTo(int last) => switch (asTypedWholeNumber) {
    final number? when number >= 1 && number <= last => number,
    _ => null,
  };
}
