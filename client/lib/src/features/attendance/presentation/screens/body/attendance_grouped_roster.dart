import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliver_tools/sliver_tools.dart';

class AttendanceGroupedRoster extends StatefulWidget {
  final List<AttendanceRosterSection> sections;
  final bool isSearching;
  final ValueChanged<MeetingRosterEntry> onToggle;
  final void Function(MeetingRosterEntry, TimeOfDay) onChangeAttendanceTime;

  const AttendanceGroupedRoster({
    required this.sections,
    required this.isSearching,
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
        for (final (section &&
                AttendanceRosterSection(
                  :key,
                  :title,
                  :studyYear,
                  :entries,
                  :presentCount,
                ))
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
                  collapsed: _isShownCollapsed(key),
                  onTap: widget.isSearching
                      ? null
                      : () => _toggleSection(section),
                ),
              ),
              SliverFixedExtentList.builder(
                itemExtent: AttendancePersonCard.kCardExtent,
                itemCount: _isShownCollapsed(key) ? 0 : entries.length,
                itemBuilder: (context, index) {
                  final entry = entries[index];
                  final isListedOnce =
                      widget.isSearching || entry.servedStudyYears.length < 2;

                  return HeroMode(
                    enabled: isListedOnce,
                    child: AttendancePersonCard(
                      key: AttendancePersonCardKeys.entry(
                        entry.person.id,
                        asServant: entry.asServant,
                      ),
                      entry: entry,
                      severalServedStudyYearsLabel: entry
                          .severalServedStudyYearsLabel(listedUnder: studyYear),
                      onToggle: widget.onToggle,
                      onChangeAttendanceTime: (time) =>
                          widget.onChangeAttendanceTime(entry, time),
                    ),
                  );
                },
              ),
            ],
          ),
      ],
    );
  }

  bool _isShownCollapsed(AttendanceRosterSectionKey key) =>
      !widget.isSearching && _collapsedKeys.contains(key);

  void _toggleSection(AttendanceRosterSection section) {
    final key = section.key;
    final isCollapsed = !_collapsedKeys.contains(key);
    context.read<RecordAttendanceCubit>().trackForCurrentMeeting(
      (meeting) => AttendanceSectionToggle(
        meeting,
        section: section,
        isCollapsed: isCollapsed,
      ),
    );
    setState(() {
      if (_collapsedKeys.remove(key)) return;

      _collapsedKeys.add(key);
    });
  }
}
