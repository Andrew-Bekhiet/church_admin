import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/person_meeting_attendance_analysis.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceFlatRoster extends StatelessWidget {
  final bool removeEndPadding;
  final List<MeetingRosterEntry> entries;
  final Map<String, PersonMeetingAttendanceAnalysis> trackRecords;
  final ValueChanged<MeetingRosterEntry> onToggle;
  final void Function(MeetingRosterEntry, TimeOfDay) onChangeAttendanceTime;

  const AttendanceFlatRoster({
    required this.entries,
    required this.onToggle,
    required this.onChangeAttendanceTime,
    this.removeEndPadding = false,
    this.trackRecords = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SliverFixedExtentList.builder(
      itemExtent: AttendancePersonCard.kCardExtent,
      itemCount: entries.length,
      itemBuilder: (_, index) {
        final entry = entries[index];

        return AttendancePersonCard(
          key: AttendancePersonCardKeys.entry(
            entry.person.id,
            asServant: entry.asServant,
          ),
          entry: entry,
          onToggle: onToggle,
          onChangeAttendanceTime: (time) => onChangeAttendanceTime(entry, time),
          removeEndPadding: removeEndPadding,
        );
      },
    );
  }
}
