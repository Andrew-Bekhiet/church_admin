import 'package:church_admin/src/core/l10n/strings.g.dart';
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

  String get label => t.notebook.item(item: this);

  String get shortLabel => switch (this) {
    prime => t.notebook.itemShort.prime,
    vespers => t.notebook.itemShort.vespers,
    compline => t.notebook.itemShort.compline,
    midnight => t.notebook.itemShort.midnight,
    bible => t.notebook.itemShort.bible,
    terce || sext || none || jesusPrayer || metanoia || fasting => label,
  };

  String get tileLabel => switch (this) {
    terce => t.notebook.itemTile.terce,
    sext => t.notebook.itemTile.sext,
    none => t.notebook.itemTile.none,
    prime ||
    vespers ||
    compline ||
    midnight ||
    bible ||
    jesusPrayer ||
    metanoia ||
    fasting => shortLabel,
  };

  const ProgramItem(this.key, {required this.icon});

  String? unitFor(int count) => switch (this) {
    bible => t.notebook.itemUnit.chapters(count: count),
    metanoia => t.notebook.itemUnit.metanoias(count: count),
    _ => null,
  };
}
