import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class NotebookItemCatalog {
  static const Map<int, ({String full, String short})> _weekdayNames = {
    0: (full: 'الأحد', short: 'أحد'),
    1: (full: 'الإثنين', short: 'اتنين'),
    2: (full: 'الثلاثاء', short: 'تلات'),
    3: (full: 'الأربعاء', short: 'أربع'),
    4: (full: 'الخميس', short: 'خميس'),
    5: (full: 'الجمعة', short: 'جمعة'),
    6: (full: 'السبت', short: 'سبت'),
  };

  static String labelFor(String key) => switch (key) {
    'prayer_prime' => 'صلاة باكر',
    'prayer_terce' => 'الساعة التالتة',
    'prayer_sext' => 'الساعة السادسة',
    'prayer_none' => 'الساعة التاسعة',
    'prayer_vespers' => 'صلاة الغروب',
    'prayer_compline' => 'صلاة النوم',
    'prayer_midnight' => 'صلاة نصف الليل',
    'bible' => 'قراءة الكتاب المقدس',
    'jesus_prayer' => 'صلاة يسوع',
    'metanoia' => 'الميطانيات',
    'fasting' => 'الصوم',
    _ => 'بند في قانونك',
  };

  /// The name on a water drop or a prayer button, where the full label is
  /// too long (`Notebook.dc.html`).
  static String shortLabelFor(String key) => switch (key) {
    'prayer_prime' => 'باكر',
    'prayer_compline' => 'النوم',
    'bible' => 'الكتاب',
    'prayer_vespers' => 'الغروب',
    'prayer_midnight' => 'نصف الليل',
    _ => labelFor(key),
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

  static String treeShapeLabel(String? shape) => switch (shape) {
    'seed' => 'بذرة',
    'sprout' => 'برعم',
    'seedling' => 'شتلة',
    'young_tree' => 'شجرة صغيرة',
    'leafy_tree' => 'شجرة مورقة',
    'big_tree' => 'شجرة كبيرة',
    'fruiting_tree' => 'شجرة مثمرة',
    'perennial_tree' => 'شجرة معمّرة',
    _ => 'شجرة جديدة',
  };

  static String weekdayLabel(int weekday) =>
      _weekdayNames[weekday]?.full ?? weekday.inArabicDigits;

  static String shortWeekdayLabel(int weekday) =>
      _weekdayNames[weekday]?.short ?? weekday.inArabicDigits;

  static String tileLabelFor(String key) => switch (key) {
    'prayer_terce' => 'التالتة',
    'prayer_sext' => 'السادسة',
    'prayer_none' => 'التاسعة',
    'bible' => 'إصحاح',
    'metanoia' => 'ميطانية',
    _ => shortLabelFor(key),
  };

  static String studyYearLabel(int studyYear) => switch (studyYear) {
    1 => 'أولى ابتدائي',
    2 => 'تانية ابتدائي',
    3 => 'تالتة ابتدائي',
    4 => 'رابعة ابتدائي',
    5 => 'خامسة ابتدائي',
    6 => 'سادسة ابتدائي',
    7 => 'أولى إعدادي',
    8 => 'تانية إعدادي',
    9 => 'تالتة إعدادي',
    10 => 'أولى ثانوي',
    11 => 'تانية ثانوي',
    12 => 'تالتة ثانوي',
    _ => 'جامعة (سنة ${(studyYear - 12).inArabicDigits})',
  };
}
