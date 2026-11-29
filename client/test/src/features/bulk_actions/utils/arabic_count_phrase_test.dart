import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final phrasesByCount = <int, String>{
    1: 'شخص واحد',
    2: 'شخصين',
    3: '${3.inArabicDigits} أشخاص',
    10: '${10.inArabicDigits} أشخاص',
    11: '${11.inArabicDigits} شخصًا',
  };

  for (final MapEntry(key: count, value: expectedPhrase)
      in phrasesByCount.entries) {
    test('$count is phrased with the noun form Arabic gives it', () {
      expect(
        count.phrasedWith(
          one: 'شخص واحد',
          two: 'شخصين',
          plural: 'أشخاص',
          singularAccusative: 'شخصًا',
        ),
        expectedPhrase,
      );
    });
  }
}
