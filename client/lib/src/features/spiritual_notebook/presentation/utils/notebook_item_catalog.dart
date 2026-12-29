import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/meetings/domain/models/study_year.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/program_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/rule_item.dart';
import 'package:church_admin/src/features/spiritual_notebook/domain/models/tree_shape.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class NotebookItemCatalog {
  static String labelFor(Translations texts, String key) =>
      switch (ProgramItem.tryParse(key)) {
        final item? => texts.notebook.item(item: item),
        null when key.startsWith(RuleItem.verseKeyPrefix) =>
          texts.notebook.verses,
        null => texts.notebook.unknownItem,
      };

  /// The name on a water drop or a prayer button, where the full label is
  /// too long (`Notebook.dc.html`).
  static String shortLabelFor(Translations texts, String key) {
    final names = texts.notebook.itemShort;

    return switch (ProgramItem.tryParse(key)) {
      ProgramItem.prime => names.prime,
      ProgramItem.vespers => names.vespers,
      ProgramItem.compline => names.compline,
      ProgramItem.midnight => names.midnight,
      ProgramItem.bible => names.bible,
      _ => labelFor(texts, key),
    };
  }

  /// The name on a rule's tile, narrower than a prayer button.
  static String tileLabelFor(Translations texts, String key) {
    final names = texts.notebook.itemTile;

    return switch (ProgramItem.tryParse(key)) {
      ProgramItem.terce => names.terce,
      ProgramItem.sext => names.sext,
      ProgramItem.none => names.none,
      _ => shortLabelFor(texts, key),
    };
  }

  /// What a target of [count] counts; none for an item that has no unit of
  /// its own.
  static String? unitFor(Translations texts, String key, {required int count}) {
    final units = texts.notebook.itemUnit;

    return switch (ProgramItem.tryParse(key)) {
      ProgramItem.bible => units.chapters(count: count),
      ProgramItem.metanoia => units.metanoias(count: count),
      _ => null,
    };
  }

  static IconData iconFor(String key) =>
      ProgramItem.tryParse(key)?.icon ?? Symbols.check_circle;

  static String treeShapeLabel(Translations texts, String? shape) =>
      switch (TreeShape.maybeFromWire(shape)) {
        final shape? => texts.notebook.treeShape(shape: shape),
        null => texts.notebook.unknownTreeShape,
      };

  static String studyYearLabel(Translations texts, int studyYear) {
    final years = texts.notebookRequests.studyYear;

    final schoolYears = [
      years.school.firstPrimary,
      years.school.secondPrimary,
      years.school.thirdPrimary,
      years.school.fourthPrimary,
      years.school.fifthPrimary,
      years.school.sixthPrimary,
      years.school.firstPreparatory,
      years.school.secondPreparatory,
      years.school.thirdPreparatory,
      years.school.firstSecondary,
      years.school.secondSecondary,
      years.school.thirdSecondary,
    ];

    return schoolYears.elementAtOrNull(studyYear - 1) ??
        years.university(year: studyYear - StudyYear.lastSchoolYearOrder);
  }
}
