import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';

abstract final class BulkActionsPhrases {
  static const String locale = 'ar_EG';

  static String secondsInWords(int seconds) => Intl.plural(
    seconds,
    one: 'ثانية واحدة',
    two: 'ثانيتين',
    few: '${seconds.inArabicDigits} ثوانٍ',
    other: '${seconds.inArabicDigits} ثانية',
    locale: locale,
  );

  static String haveAPhoneAgreeingWith(int count) => Intl.plural(
    count,
    one: 'لديه رقم',
    two: 'لديهما رقم',
    other: 'لديهم رقم',
    locale: locale,
  );
}
