import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';

extension PeopleCountedWords on int {
  /// This many people with their noun, for [members], [servants] or both.
  String peopleInWords({required bool members, required bool servants}) {
    final (one, two, few) = switch ((members, servants)) {
      (true, true) => ('مخدوم وخادم', 'مخدومين وخدام', 'مخدومين وخدام'),
      (false, true) => ('خادم', 'خادمين', 'خدام'),
      _ => ('مخدوم', 'مخدومين', 'مخدومين'),
    };
    final noun = Intl.plural(
      this,
      one: one,
      two: two,
      few: few,
      other: one,
      locale: 'ar_EG',
    );

    return '$inArabicDigits $noun';
  }
}
