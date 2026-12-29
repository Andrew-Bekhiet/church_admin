import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/streak_in_words.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('StreakInWords', () {
    test('names the first day and two days in words', () {
      expect(1.streakInWords, 'أول يوم');
      expect(2.streakInWords, 'يومين ورا بعض');
    });

    test('counts three to ten days with «أيام»', () {
      expect(3.streakInWords, '${3.inArabicDigits} أيام ورا بعض');
      expect(10.streakInWords, '${10.inArabicDigits} أيام ورا بعض');
    });

    test('counts eleven days and more with «يوم»', () {
      expect(11.streakInWords, '${11.inArabicDigits} يوم ورا بعض');
    });
  });
}
