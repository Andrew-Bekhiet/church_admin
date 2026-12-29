import 'package:church_admin/src/core/utils/arabic_count_noun.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';

extension StreakInWords on int {
  /// «٣ أيام ورا بعض»: a streak of this many days, with Arabic's count
  /// words.
  String get streakInWords => switch (this) {
    1 => 'أول يوم',
    ArabicCountNoun.dualCount => 'يومين ورا بعض',
    <= ArabicCountNoun.largestPluralCount => '$inArabicDigits أيام ورا بعض',
    _ => '$inArabicDigits يوم ورا بعض',
  };
}
