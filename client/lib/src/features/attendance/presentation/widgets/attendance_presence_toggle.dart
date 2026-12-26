import 'package:church_admin/church_admin.dart';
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
    final colorScheme = ColorScheme.of(context);

    return AttendanceLabelledToggle(
      selected: entry.attended,
      label: switch (entry.attendanceTime) {
        final time? => DateFormat.jm('ar').format(time),
        null => 'حضور',
      },
      semanticsLabel: 'حضور ${entry.person.name}',
      icon: const AttendanceCheckIcon(),
      fillColor: colorScheme.inverseSurface,
      iconColor: colorScheme.onInverseSurface,
      selectedLabelColor: colorScheme.onSurface,
      onTap: onToggle,
      onLongPress: entry.attended ? onChangeAttendanceTime : null,
    );
  }
}
