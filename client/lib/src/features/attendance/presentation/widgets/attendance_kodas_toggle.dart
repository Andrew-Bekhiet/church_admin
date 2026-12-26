import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceKodasToggle extends StatelessWidget {
  final Person person;
  final bool? tookCommunion;
  final VoidCallback onToggle;

  const AttendanceKodasToggle({
    required this.person,
    required this.tookCommunion,
    required this.onToggle,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = ColorScheme.of(context);

    return AttendanceLabelledToggle(
      selected: tookCommunion ?? false,
      label: 'تناول',
      semanticsLabel: 'تناول ${person.name}',
      icon: const KodasChaliceIcon(),
      fillColor: colorScheme.primary,
      iconColor: colorScheme.onPrimary,
      selectedLabelColor: colorScheme.primary,
      onTap: tookCommunion == null ? null : onToggle,
    );
  }
}
