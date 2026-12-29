import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_state.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/body/attendance_roster_row.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_group_header.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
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
    final texts = Translations.of(context).attendance;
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
                groupName: studyYear?.name ?? texts.groupedRoster.noStudyYear,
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
              itemBuilder: (_, index) {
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
