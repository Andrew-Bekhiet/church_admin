import 'package:church_admin/church_admin.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

class NotebookItemCatalog {
  static const String _locale = 'ar_EG';
  static const Map<int, String> _shortWeekdayNames = {
    0: 'أحد',
    1: 'اتنين',
    2: 'تلات',
    3: 'أربع',
    4: 'خميس',
    5: 'جمعة',
    6: 'سبت',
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

  static String weekdayLabel(int weekday) => switch (weekday) {
    0 => 'الأحد',
    1 => 'الإثنين',
    2 => 'الثلاثاء',
    3 => 'الأربعاء',
    4 => 'الخميس',
    5 => 'الجمعة',
    6 => 'السبت',
    _ => weekday.inArabicDigits,
  };

  static String shortWeekdayLabel(int weekday) =>
      _shortWeekdayNames[weekday] ?? weekday.inArabicDigits;

  /// The name on a rule's tile, narrower than a prayer button.
  static String tileLabelFor(String key) => switch (key) {
    'prayer_terce' => 'التالتة',
    'prayer_sext' => 'السادسة',
    'prayer_none' => 'التاسعة',
    _ => shortLabelFor(key),
  };

  /// What a target of [count] counts; none for an item that has no unit of
  /// its own.
  static String? unitFor(String key, {required int count}) => switch (key) {
    'bible' => Intl.plural(
      count,
      few: 'إصحاحات',
      other: 'إصحاح',
      locale: _locale,
    ),
    'metanoia' => Intl.plural(
      count,
      few: 'ميطانيات',
      other: 'ميطانية',
      locale: _locale,
    ),
    _ => null,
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
