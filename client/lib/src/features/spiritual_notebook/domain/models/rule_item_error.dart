import 'package:church_admin/church_admin.dart';

enum RuleItemError {
  noDay,
  targetOutOfRange;

  String messageFor(RuleItem item) => switch (this) {
    noDay => 'اختار يوم واحد على الأقل',
    targetOutOfRange =>
      'اكتب رقم من ${1.inArabicDigits} '
          'لـ ${item.highestTarget.inArabicDigits}',
  };
}
