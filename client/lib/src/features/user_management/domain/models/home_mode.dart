import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

enum HomeMode {
  sundaySchool(
    label: 'مدارس الأحد',
    icon: Symbols.school,
  ),
  churchData(
    label: 'الافتقاد',
    icon: Symbols.church,
  );

  final String label;
  final IconData icon;

  HomeMode get other => switch (this) {
    sundaySchool => churchData,
    churchData => sundaySchool,
  };

  const HomeMode({
    required this.label,
    required this.icon,
  });
}
