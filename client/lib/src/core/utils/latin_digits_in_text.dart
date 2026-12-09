/// A number typed on a phone set to Arabic, in the Latin digits
/// `int.tryParse` reads: the way back from `withArabicDigits`.
extension LatinDigitsInText on String {
  static const int _latinZero = 0x30;
  static const int _arabicIndicZero = 0x0660;
  static const int _arabicIndicNine = 0x0669;
  static const int _persianZero = 0x06F0;
  static const int _persianNine = 0x06F9;

  /// Its Arabic-Indic («٣٢٠») and Persian («۳۲۰») digits as Latin ones
  /// («320»); anything else stays as written.
  String get withLatinDigits => String.fromCharCodes([
    for (final unit in codeUnits)
      switch (unit) {
        >= _arabicIndicZero && <= _arabicIndicNine =>
          unit - _arabicIndicZero + _latinZero,
        >= _persianZero && <= _persianNine => unit - _persianZero + _latinZero,
        _ => unit,
      },
  ]);
}
