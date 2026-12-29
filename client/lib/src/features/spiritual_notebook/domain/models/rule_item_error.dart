import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';

enum RuleItemError {
  noDay,
  targetOutOfRange;

  String messageFor(RuleItem item) => switch (this) {
    noDay => 'اختار يوم واحد على الأقل',
    targetOutOfRange =>
      'اكتب رقم من ${1.inArabicDigits} '
          'لـ ${item.maxTarget.inArabicDigits}',
  };
}
