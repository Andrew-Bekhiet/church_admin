import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_check_icon.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_labelled_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

class AttendancePresenceToggle extends StatelessWidget {
  final MeetingRosterEntry entry;
  final VoidCallback onToggle;
  final VoidCallback onChangeAttendanceTime;

  const AttendancePresenceToggle({
    required this.entry,
    required this.onToggle,
    required this.onChangeAttendanceTime,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).attendance.presenceToggle;
    final colorScheme = ColorScheme.of(context);

    return AttendanceLabelledToggle(
      key: AttendancePersonCardKeys.attendanceToggle,
      selected: entry.attended,
      label: switch (entry.attendanceTime) {
        final time? => DateFormat.jm('ar').format(time),
        null => texts.label,
      },
      semanticsLabel: texts.semantics(name: entry.person.name),
      icon: const AttendanceCheckIcon(),
      fillColor: colorScheme.inverseSurface,
      iconColor: colorScheme.onInverseSurface,
      selectedLabelColor: colorScheme.onSurface,
      onTap: onToggle,
      onLongPress: entry.attended ? onChangeAttendanceTime : null,
    );
  }
}
