import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:church_admin/src/features/data_entry/domain/models/study_year.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_shape.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class NotebookItemCatalog {
  static const Map<int, String> _schoolYearLabels = {
    1: 'أولى ابتدائي',
    2: 'تانية ابتدائي',
    3: 'تالتة ابتدائي',
    4: 'رابعة ابتدائي',
    5: 'خامسة ابتدائي',
    6: 'سادسة ابتدائي',
    7: 'أولى إعدادي',
    8: 'تانية إعدادي',
    9: 'تالتة إعدادي',
    10: 'أولى ثانوي',
    11: 'تانية ثانوي',
    12: 'تالتة ثانوي',
  };

  static String labelFor(String key) =>
      ProgramItem.tryParse(key)?.label ??
      (key.startsWith(RuleItem.verseKeyPrefix) ? 'آيات' : 'بند في قانونك');

  /// The name on a water drop or a prayer button, where the full label is
  /// too long (`Notebook.dc.html`).
  static String shortLabelFor(String key) =>
      ProgramItem.tryParse(key)?.shortLabel ?? labelFor(key);

  static IconData iconFor(String key) =>
      ProgramItem.tryParse(key)?.icon ?? Symbols.check_circle;

  static String treeShapeLabel(String? shape) =>
      TreeShape.maybeFromWire(shape)?.label ?? 'شجرة جديدة';

  /// The name on a rule's tile, narrower than a prayer button.
  static String tileLabelFor(String key) =>
      ProgramItem.tryParse(key)?.tileLabel ?? shortLabelFor(key);

  /// What a target of [count] counts; none for an item that has no unit of
  /// its own.
  static String? unitFor(String key, {required int count}) =>
      ProgramItem.tryParse(key)?.unitFor(count);

  static String studyYearLabel(int studyYear) =>
      _schoolYearLabels[studyYear] ??
      'جامعة (سنة ${(studyYear - StudyYear.lastSchoolYearOrder).inArabicDigits})';
}
