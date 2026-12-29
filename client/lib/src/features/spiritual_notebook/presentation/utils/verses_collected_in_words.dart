import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:intl/intl.dart';

extension VersesCollectedInWords on int {
  static const String _locale = 'ar_EG';

  String get versesCollectedInWords => Intl.plural(
    this,
    one: 'آية واحدة جمعتها',
    two: 'آيتين جمعتهم',
    few: '$inArabicDigits آيات جمعتهم',
    other: '$inArabicDigits آية جمعتهم',
    locale: _locale,
  );
}
