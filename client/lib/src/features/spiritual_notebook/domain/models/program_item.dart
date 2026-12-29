import 'package:collection/collection.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum ProgramItem {
  prime(
    'prayer_prime',
    icon: Symbols.wb_twilight,
  ),
  terce(
    'prayer_terce',
    icon: Symbols.wb_sunny,
  ),
  sext(
    'prayer_sext',
    icon: Symbols.wb_sunny,
  ),
  none(
    'prayer_none',
    icon: Symbols.wb_sunny,
  ),
  vespers(
    'prayer_vespers',
    icon: Symbols.nights_stay,
  ),
  compline(
    'prayer_compline',
    icon: Symbols.dark_mode,
  ),
  midnight(
    'prayer_midnight',
    icon: Symbols.dark_mode,
  ),
  bible(
    'bible',
    icon: Symbols.menu_book,
  ),
  jesusPrayer(
    'jesus_prayer',
    icon: Symbols.favorite,
  ),
  metanoia(
    'metanoia',
    icon: Symbols.self_improvement,
  ),
  fasting(
    'fasting',
    icon: Symbols.eco,
  );

  static ProgramItem? tryParse(String key) =>
      values.firstWhereOrNull((item) => item.key == key);

  final String key;
  final IconData icon;

  const ProgramItem(this.key, {required this.icon});
}
