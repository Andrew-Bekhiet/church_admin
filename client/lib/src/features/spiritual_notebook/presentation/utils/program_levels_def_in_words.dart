import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_levels_def.dart';

extension ProgramLevelsDefInWords on ProgramLevelsDef {
  String levelNameIn(Translations texts, int level) {
    final index = level - 1;
    if (index >= 0 && index < names.length) return names[index];

    return texts.notebook.level(level: level.inArabicDigits);
  }
}
