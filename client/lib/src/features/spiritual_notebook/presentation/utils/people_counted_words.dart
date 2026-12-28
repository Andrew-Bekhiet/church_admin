import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';

extension PeopleCountedWords on int {
  /// This many people with the noun of [audiences].
  String peopleInWords(List<GroupAudience> audiences) {
    final (one, two, few) = switch ((
      audiences.contains(GroupAudience.members),
      audiences.contains(GroupAudience.servants),
    )) {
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
