import 'package:church_admin/church_admin.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/attendance_roster_row.dart';
import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliver_tools/sliver_tools.dart';

class AttendanceGroupedRoster extends StatefulWidget {
  final List<MeetingRosterEntry> entries;

  const AttendanceGroupedRoster({required this.entries, super.key});

  @override
  State<AttendanceGroupedRoster> createState() =>
      _AttendanceGroupedRosterState();
}

class _AttendanceGroupedRosterState extends State<AttendanceGroupedRoster> {
  final Set<int> _collapsedKeys = {};

  @override
  Widget build(BuildContext context) {
    final haveDayRecordsArrived = context.select<RecordAttendanceCubit, bool>(
      (cubit) => switch (cubit.state) {
        RecordAttendanceLoaded(:final haveDayRecordsArrived) =>
          haveDayRecordsArrived,
        RecordAttendanceLoading() => false,
      },
    );
    final sections = widget.entries.groupListsBy((e) => e.person.studyYear);

    return SliverMainAxisGroup(
      slivers: sections.entries.map((e) {
        final MapEntry(key: studyYear, value: entries) = e;

        final key = studyYear?.order;
        final collapsed = _collapsedKeys.contains(key);
        final presentCount = haveDayRecordsArrived
            ? entries.where((e) => e.attended).length
            : null;

        return MultiSliver(
          pushPinnedChildren: true,
          children: [
            SliverPinnedHeader(
              child: AttendanceGroupHeader(
                groupName: studyYear?.name ?? 'بدون سنة دراسية',
                presentCount: presentCount,
                absentCount: switch (presentCount) {
                  final presentCount? => entries.length - presentCount,
                  null => null,
                },
                totalCount: entries.length,
                collapsed: collapsed,
                onTap: () => _toggleSection(key, entries.length),
              ),
            ),
            SliverFixedExtentList.builder(
              itemExtent: AttendancePersonCard.kCardExtent,
              itemCount: collapsed ? 0 : entries.length,
              itemBuilder: (context, index) {
                final entry = entries[index];

                return AttendanceRosterRow(
                  key: ValueKey((entry.person.id, entry.asServant)),
                  entry: entry,
                );
              },
            ),
          ],
        );
      }).toList(),
    );
  }

  void _toggleSection(int? key, int sectionPersonCount) {
    if (key == null) return;

    final isCollapsed = !_collapsedKeys.contains(key);
    context.read<RecordAttendanceCubit>().trackForCurrentMeeting(
      (meeting) => AttendanceSectionToggle(
        meeting,
        isCollapsed: isCollapsed,
        sectionPersonCount: sectionPersonCount,
      ),
    );
    setState(() {
      if (_collapsedKeys.remove(key)) return;

      _collapsedKeys.add(key);
    });
  }
}
