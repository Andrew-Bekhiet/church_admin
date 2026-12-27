import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_shape.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class NotebookItemCatalog {
  static final Map<int, String> _schoolYearLabels = {
    1: t.notebookRequests.studyYear.school.firstPrimary,
    2: t.notebookRequests.studyYear.school.secondPrimary,
    3: t.notebookRequests.studyYear.school.thirdPrimary,
    4: t.notebookRequests.studyYear.school.fourthPrimary,
    5: t.notebookRequests.studyYear.school.fifthPrimary,
    6: t.notebookRequests.studyYear.school.sixthPrimary,
    7: t.notebookRequests.studyYear.school.firstPreparatory,
    8: t.notebookRequests.studyYear.school.secondPreparatory,
    9: t.notebookRequests.studyYear.school.thirdPreparatory,
    10: t.notebookRequests.studyYear.school.firstSecondary,
    11: t.notebookRequests.studyYear.school.secondSecondary,
    12: t.notebookRequests.studyYear.school.thirdSecondary,
  };

  static String labelFor(String key) =>
      ProgramItem.tryParse(key)?.label ??
      (key.startsWith(RuleItem.verseKeyPrefix)
          ? t.notebook.verses
          : t.notebook.unknownItem);

  /// The name on a water drop or a prayer button, where the full label is
  /// too long (`Notebook.dc.html`).
  static String shortLabelFor(String key) =>
      ProgramItem.tryParse(key)?.shortLabel ?? labelFor(key);

  static IconData iconFor(String key) =>
      ProgramItem.tryParse(key)?.icon ?? Symbols.check_circle;

  static String treeShapeLabel(String? shape) =>
      TreeShape.maybeFromWire(shape)?.label ?? t.notebook.unknownTreeShape;

  /// The name on a rule's tile, narrower than a prayer button.
  static String tileLabelFor(String key) =>
      ProgramItem.tryParse(key)?.tileLabel ?? shortLabelFor(key);

  /// What a target of [count] counts; none for an item that has no unit of
  /// its own.
  static String? unitFor(String key, {required int count}) =>
      ProgramItem.tryParse(key)?.unitFor(count);

  static String studyYearLabel(int studyYear) =>
      _schoolYearLabels[studyYear] ??
      t.notebookRequests.studyYear.university(
        year: studyYear - StudyYear.lastSchoolYearOrder,
      );
}
