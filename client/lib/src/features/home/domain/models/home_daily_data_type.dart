import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum HomeDailyDataType {
  verse(Symbols.menu_book, canShowAnother: true),
  sneksar(Symbols.history_edu, canShowAnother: false),
  saying(Symbols.format_quote, canShowAnother: true);

  final IconData icon;
  final bool canShowAnother;

  String get title => t.home.dailyTypeTitle(type: this);

  String get label => t.home.dailyTypeLabel(type: this);

  const HomeDailyDataType(this.icon, {required this.canShowAnother});
}
