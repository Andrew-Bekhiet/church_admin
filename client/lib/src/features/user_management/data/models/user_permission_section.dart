import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

enum UserPermissionSection {
  general(icon: Symbols.shield),
  scopeBound(
    icon: Symbols.shield_person,
    helper: 'تُطبَّق فقط على الأشخاص الذين يستطيع المستخدم تعديل بياناتهم',
  );

  final IconData icon;
  final String? helper;

  const UserPermissionSection({required this.icon, this.helper});
}
