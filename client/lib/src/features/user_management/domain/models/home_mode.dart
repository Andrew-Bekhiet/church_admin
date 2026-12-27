import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum HomeMode {
  sundaySchool(icon: Symbols.school),
  churchData(icon: Symbols.church);

  final IconData icon;

  HomeMode get other => switch (this) {
    sundaySchool => churchData,
    churchData => sundaySchool,
  };

  const HomeMode({required this.icon});
}
