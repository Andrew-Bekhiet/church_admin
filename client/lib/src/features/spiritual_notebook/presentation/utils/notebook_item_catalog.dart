import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/utils/arabic_digits.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class NotebookItemCatalog {
  static String labelFor(Translations texts, String key) => switch (key) {
    'prayer_prime' => texts.notebook.item.prayerPrime,
    'prayer_terce' => texts.notebook.item.prayerTerce,
    'prayer_sext' => texts.notebook.item.prayerSext,
    'prayer_none' => texts.notebook.item.prayerNone,
    'prayer_vespers' => texts.notebook.item.prayerVespers,
    'prayer_compline' => texts.notebook.item.prayerCompline,
    'prayer_midnight' => texts.notebook.item.prayerMidnight,
    'bible' => texts.notebook.item.bible,
    'jesus_prayer' => texts.notebook.item.jesusPrayer,
    'metanoia' => texts.notebook.item.metanoia,
    'fasting' => texts.notebook.item.fasting,
    _ => texts.notebook.unknownItem,
  };

  /// The name on a water drop or a prayer button, where the full label is
  /// too long (`Notebook.dc.html`).
  static String shortLabelFor(Translations texts, String key) => switch (key) {
    'prayer_prime' => texts.notebook.itemShort.prayerPrime,
    'prayer_compline' => texts.notebook.itemShort.prayerCompline,
    'bible' => texts.notebook.itemShort.bible,
    'prayer_vespers' => texts.notebook.itemShort.prayerVespers,
    'prayer_midnight' => texts.notebook.itemShort.prayerMidnight,
    _ => labelFor(texts, key),
  };

  static IconData iconFor(String key) => switch (key) {
    'prayer_prime' => Symbols.wb_twilight,
    'prayer_terce' || 'prayer_sext' || 'prayer_none' => Symbols.wb_sunny,
    'prayer_vespers' => Symbols.nights_stay,
    'prayer_compline' || 'prayer_midnight' => Symbols.dark_mode,
    'bible' => Symbols.menu_book,
    'jesus_prayer' => Symbols.favorite,
    'metanoia' => Symbols.self_improvement,
    'fasting' => Symbols.eco,
    _ => Symbols.check_circle,
  };

  static String treeShapeLabel(Translations texts, String? shape) =>
      switch (shape) {
        'seed' => texts.notebook.treeShape.seed,
        'sprout' => texts.notebook.treeShape.sprout,
        'seedling' => texts.notebook.treeShape.seedling,
        'young_tree' => texts.notebook.treeShape.youngTree,
        'leafy_tree' => texts.notebook.treeShape.leafyTree,
        'big_tree' => texts.notebook.treeShape.bigTree,
        'fruiting_tree' => texts.notebook.treeShape.fruitingTree,
        'perennial_tree' => texts.notebook.treeShape.perennialTree,
        _ => texts.notebook.unknownTreeShape,
      };

  static String weekdayLabel(Translations texts, int weekday) =>
      switch (weekday) {
        0 => texts.notebook.weekday.sunday,
        1 => texts.notebook.weekday.monday,
        2 => texts.notebook.weekday.tuesday,
        3 => texts.notebook.weekday.wednesday,
        4 => texts.notebook.weekday.thursday,
        5 => texts.notebook.weekday.friday,
        6 => texts.notebook.weekday.saturday,
        _ => weekday.inArabicDigits,
      };

  static String studyYearLabel(Translations texts, int studyYear) =>
      switch (studyYear) {
        1 => texts.notebookRequests.studyYear.school.firstPrimary,
        2 => texts.notebookRequests.studyYear.school.secondPrimary,
        3 => texts.notebookRequests.studyYear.school.thirdPrimary,
        4 => texts.notebookRequests.studyYear.school.fourthPrimary,
        5 => texts.notebookRequests.studyYear.school.fifthPrimary,
        6 => texts.notebookRequests.studyYear.school.sixthPrimary,
        7 => texts.notebookRequests.studyYear.school.firstPreparatory,
        8 => texts.notebookRequests.studyYear.school.secondPreparatory,
        9 => texts.notebookRequests.studyYear.school.thirdPreparatory,
        10 => texts.notebookRequests.studyYear.school.firstSecondary,
        11 => texts.notebookRequests.studyYear.school.secondSecondary,
        12 => texts.notebookRequests.studyYear.school.thirdSecondary,
        _ => texts.notebookRequests.studyYear.university(
          year: (studyYear - 12).inArabicDigits,
        ),
      };
}
