import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final phrasesByCount = <int, String>{
    1: 'مخدوم واحد',
    2: 'مخدومَين',
    3: '${3.inArabicDigits} مخدومين',
    10: '${10.inArabicDigits} مخدومين',
    11: '${11.inArabicDigits} مخدومًا',
  };

  for (final MapEntry(key: count, value: expectedPhrase)
      in phrasesByCount.entries) {
    test('$count is phrased with the noun form Arabic gives it', () {
      expect(
        count.phrasedWith(
          one: 'مخدوم واحد',
          two: 'مخدومَين',
          plural: 'مخدومين',
          singularAccusative: 'مخدومًا',
        ),
        expectedPhrase,
      );
    });
  }
}
