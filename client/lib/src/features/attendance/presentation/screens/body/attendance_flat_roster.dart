import 'package:church_admin/church_admin.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceFlatRoster extends StatelessWidget {
  final bool removeEndPadding;
  final List<MeetingRosterEntry> entries;
  final Map<String, PersonMeetingAttendanceAnalysis> trackRecords;
  final AttendanceRecordingMode mode;
  final bool haveDayRecordsArrived;
  final ValueChanged<MeetingRosterEntry> onToggle;
  final void Function(MeetingRosterEntry, TimeOfDay) onChangeAttendanceTime;

  const AttendanceFlatRoster({
    required this.entries,
    required this.mode,
    required this.haveDayRecordsArrived,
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
      itemBuilder: (context, index) {
        final entry = entries[index];

        return AttendancePersonCard(
          key: AttendancePersonCardKeys.entry(
            entry.person.id,
            asServant: entry.asServant,
          ),
          entry: entry,
          mode: mode,
          haveDayRecordsArrived: haveDayRecordsArrived,
          onToggle: onToggle,
          onChangeAttendanceTime: (time) => onChangeAttendanceTime(entry, time),
          removeEndPadding: removeEndPadding,
        );
      },
    );
  }
}
