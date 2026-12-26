import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliver_tools/sliver_tools.dart';

class AttendanceGroupedRoster extends StatefulWidget {
  final List<AttendanceRosterSection> sections;
  final ValueChanged<MeetingRosterEntry> onToggle;
  final void Function(MeetingRosterEntry, TimeOfDay) onChangeAttendanceTime;

  const AttendanceGroupedRoster({
    required this.sections,
    required this.onToggle,
    required this.onChangeAttendanceTime,
    super.key,
  });

  @override
  State<AttendanceGroupedRoster> createState() =>
      _AttendanceGroupedRosterState();
}

abstract final class AttendanceGroupedRosterKeys extends WidgetKeys {
  static Key sectionFor(AttendanceRosterSectionKey section) =>
      ValueKey((AttendanceGroupedRosterKeys, #sectionFor, section));
  static Key headerFor(AttendanceRosterSectionKey section) =>
      ValueKey((AttendanceGroupedRosterKeys, #headerFor, section));
}

class _AttendanceGroupedRosterState extends State<AttendanceGroupedRoster> {
  final Set<AttendanceRosterSectionKey> _collapsedKeys = {};

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: [
        for (final AttendanceRosterSection(
              :key,
              :title,
              :studyYear,
              :entries,
              :presentCount,
            )
            in widget.sections)
          MultiSliver(
            key: AttendanceGroupedRosterKeys.sectionFor(key),
            pushPinnedChildren: true,
            children: [
              SliverPinnedHeader(
                child: AttendanceGroupHeader(
                  key: AttendanceGroupedRosterKeys.headerFor(key),
                  groupName: title,
                  presentCount: presentCount,
                  absentCount: entries.length - presentCount,
                  totalCount: entries.length,
                  collapsed: _collapsedKeys.contains(key),
                  onTap: () => _toggleSection(key, entries.length),
                ),
              ),
              SliverFixedExtentList.builder(
                itemExtent: AttendancePersonCard.kCardExtent,
                itemCount: _collapsedKeys.contains(key) ? 0 : entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];

                  return AttendancePersonCard(
                    key: AttendancePersonCardKeys.entry(
                      entry.person.id,
                      asServant: entry.asServant,
                    ),
                    entry: entry,
                    otherServedStudyYearsLabel: entry
                        .otherServedStudyYearsLabel(listedUnder: studyYear),
                    onToggle: widget.onToggle,
                    onChangeAttendanceTime: (time) =>
                        widget.onChangeAttendanceTime(entry, time),
                  );
                },
              ),
            ],
          ),
      ],
    );
  }

  void _toggleSection(AttendanceRosterSectionKey key, int sectionPersonCount) {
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
