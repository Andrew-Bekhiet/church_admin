import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/attendance_roster_row.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceFlatRoster extends StatelessWidget {
  final bool removeEndPadding;
  final List<MeetingRosterEntry> entries;
  final Map<String, PersonMeetingAttendanceAnalysis> trackRecords;

  const AttendanceFlatRoster({
    required this.entries,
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

        return AttendanceRosterRow(
          key: ValueKey((entry.person.id, entry.asServant)),
          entry: entry,
          removeEndPadding: removeEndPadding,
        );
      },
    );
  }
}
