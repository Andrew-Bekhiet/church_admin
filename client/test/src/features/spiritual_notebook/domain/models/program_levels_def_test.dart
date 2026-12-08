import 'package:church_admin/church_admin.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ProgramLevelsDef.nameForLevel', () {
    const levels = ProgramLevelsDef(
      count: 4,
      partsPerLevel: 2,
      daysPerPart: 120,
      names: ['المبتدئ'],
    );

    test('takes the name the program gives the level', () {
      expect(levels.nameForLevel(1), levels.names.first);
    });

    test('numbers a level the program has not named in Arabic digits', () {
      expect(levels.nameForLevel(3), 'المستوى ${3.inArabicDigits}');
    });
  });
}
