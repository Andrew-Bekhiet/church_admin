import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_levels_def.dart';
import 'package:church_admin/src/features/spiritual_notebook/presentation/utils/program_levels_def_in_words.dart';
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
      expect(levels.levelNameIn(t, 1), levels.names.first);
    });

    test('numbers a level the program has not named in Arabic digits', () {
      expect(levels.levelNameIn(t, 3), 'المستوى ${3.inArabicDigits}');
    });
  });
}
