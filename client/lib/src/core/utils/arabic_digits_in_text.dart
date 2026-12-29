import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:intl/intl.dart';

/// A time, a day or another text from the server in Arabic-Indic digits,
/// written by intl in `ar_EG` as [ArabicDigits] writes a count.
extension ArabicDigitsInText on String {
  static const String _locale = 'ar_EG';
  static const String _wireLocale = 'en_US';
  static const String _wireTime = 'HH:mm';
  static const String _wireDay = 'yyyy-MM-dd';

  /// A time the Core sends («20:00»), as [DateFormat] writes it: «٢٠:٠٠».
  String get asArabicTime => _writtenAgainAs(_wireTime);

  /// A day the Core sends («2026-12-07»), as [DateFormat] writes it:
  /// «٢٠٢٦-١٢-٠٧».
  String get asArabicDay => _writtenAgainAs(_wireDay);

  /// Every digit of a text, such as a phone («+20 0100»), as [NumberFormat]
  /// writes it, in the order written and leading zeros kept.
  String get withArabicDigits => split('')
      .map((character) => int.tryParse(character)?.inArabicDigits ?? character)
      .join();

  // This text read as [pattern] and written again in `ar_EG`; a text that is
  // not [pattern] keeps its words.
  String _writtenAgainAs(String pattern) =>
      switch (DateFormat(pattern, _wireLocale).tryParseStrict(this, true)) {
        final parsed? => DateFormat(pattern, _locale).format(parsed),
        null => withArabicDigits,
      };
}
