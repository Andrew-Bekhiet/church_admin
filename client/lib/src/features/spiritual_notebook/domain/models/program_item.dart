import 'package:collection/collection.dart';
import 'package:intl/intl.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum ProgramItem {
  prime(
    'prayer_prime',
    label: 'صلاة باكر',
    icon: Symbols.wb_twilight,
    shortLabel: 'باكر',
  ),
  terce(
    'prayer_terce',
    label: 'الساعة التالتة',
    icon: Symbols.wb_sunny,
    tileLabel: 'التالتة',
  ),
  sext(
    'prayer_sext',
    label: 'الساعة السادسة',
    icon: Symbols.wb_sunny,
    tileLabel: 'السادسة',
  ),
  none(
    'prayer_none',
    label: 'الساعة التاسعة',
    icon: Symbols.wb_sunny,
    tileLabel: 'التاسعة',
  ),
  vespers(
    'prayer_vespers',
    label: 'صلاة الغروب',
    icon: Symbols.nights_stay,
    shortLabel: 'الغروب',
  ),
  compline(
    'prayer_compline',
    label: 'صلاة النوم',
    icon: Symbols.dark_mode,
    shortLabel: 'النوم',
  ),
  midnight(
    'prayer_midnight',
    label: 'صلاة نصف الليل',
    icon: Symbols.dark_mode,
    shortLabel: 'نصف الليل',
  ),
  bible(
    'bible',
    label: 'قراءة الكتاب المقدس',
    icon: Symbols.menu_book,
    shortLabel: 'الكتاب',
    unit: (few: 'إصحاحات', other: 'إصحاح'),
  ),
  jesusPrayer(
    'jesus_prayer',
    label: 'صلاة يسوع',
    icon: Symbols.favorite,
  ),
  metanoia(
    'metanoia',
    label: 'الميطانيات',
    icon: Symbols.self_improvement,
    unit: (few: 'ميطانيات', other: 'ميطانية'),
  ),
  fasting(
    'fasting',
    label: 'الصوم',
    icon: Symbols.eco,
  );

  static const String _locale = 'ar_EG';

  static ProgramItem? tryParse(String key) =>
      values.firstWhereOrNull((item) => item.key == key);

  final String key;
  final String label;
  final IconData icon;
  final String? _shortLabel;
  final String? _tileLabel;
  final ({String few, String other})? _unit;

  String get shortLabel => _shortLabel ?? label;

  String get tileLabel => _tileLabel ?? shortLabel;

  const ProgramItem(
    this.key, {
    required this.label,
    required this.icon,
    this._shortLabel,
    this._tileLabel,
    this._unit,
  });

  String? unitFor(int count) => switch (_unit) {
    (:final few, :final other) => Intl.plural(
      count,
      few: few,
      other: other,
      locale: _locale,
    ),
    null => null,
  };
}
