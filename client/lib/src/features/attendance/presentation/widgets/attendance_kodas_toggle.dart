import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_labelled_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/kodas_chalice_icon.dart';
import 'package:church_admin/src/features/people/domain/models/person.dart';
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
    final texts = Translations.of(context).attendance;
    final colorScheme = ColorScheme.of(context);

    return AttendanceLabelledToggle(
      selected: tookCommunion ?? false,
      label: texts.communionToggle.label,
      semanticsLabel: texts.communionToggle.semantics(name: person.name),
      icon: const KodasChaliceIcon(),
      fillColor: colorScheme.primary,
      iconColor: colorScheme.onPrimary,
      selectedLabelColor: colorScheme.primary,
      onTap: tookCommunion == null ? null : onToggle,
    );
  }
}
