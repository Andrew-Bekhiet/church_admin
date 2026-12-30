import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/domain/models/attendance_roster_section.dart';
import 'package:church_admin/src/features/attendance/domain/models/meeting_roster_entry.dart';
import 'package:church_admin/src/features/attendance/domain/models/whole_scope.dart';
import 'package:church_admin/src/features/attendance/presentation/utils/attendance_roster_section_title.dart';
import 'package:church_admin/src/features/attendance/presentation/utils/several_served_study_years.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_group_header.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_person_card.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sliver_tools/sliver_tools.dart';

class AttendanceGroupedRoster extends StatefulWidget {
  final List<AttendanceRosterSection> sections;
  final WholeScope wholeScope;
  final bool isSearching;
  final ValueChanged<MeetingRosterEntry> onToggle;
  final void Function(MeetingRosterEntry, TimeOfDay) onChangeAttendanceTime;

  const AttendanceGroupedRoster({
    required this.sections,
    required this.wholeScope,
    required this.isSearching,
    required this.onToggle,
    required this.onChangeAttendanceTime,
    super.key,
  });

  @override
  State<AttendanceGroupedRoster> createState() =>
      _AttendanceGroupedRosterState();
}

class _AttendanceGroupedRosterState extends State<AttendanceGroupedRoster> {
  final Set<AttendanceRosterSectionKey> _collapsedKeys = {};

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context);

    return SliverMainAxisGroup(
      slivers: [
        for (final (section &&
                AttendanceRosterSection(
                  :key,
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
                  groupName: section.titleIn(
                    texts,
                    wholeScope: widget.wholeScope,
                  ),
                  presentCount: presentCount,
                  absentCount: entries.length - presentCount,
                  totalCount: entries.length,
                  collapsed: _isShownCollapsed(key),
                  onTap: widget.isSearching
                      ? null
                      : () => _toggleSection(key, entries.length),
                ),
              ),
              SliverFixedExtentList.builder(
                itemExtent: AttendancePersonCard.kCardExtent,
                itemCount: _isShownCollapsed(key) ? 0 : entries.length,
                itemBuilder: (_, index) {
                  final entry = entries[index];
                  final isListedOnce =
                      widget.isSearching || !entry.servesSeveralStudyYears;

                  return HeroMode(
                    enabled: isListedOnce,
                    child: AttendancePersonCard(
                      key: AttendancePersonCardKeys.entry(
                        entry.person.id,
                        asServant: entry.asServant,
                      ),
                      entry: entry,
                      severalServedStudyYearsLabel: entry
                          .severalServedStudyYearsIn(
                            texts,
                            listedUnder: studyYear,
                          ),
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

abstract final class AttendanceGroupedRosterKeys extends WidgetKeys {
  static Key sectionFor(AttendanceRosterSectionKey section) =>
      ValueKey((AttendanceGroupedRosterKeys, #sectionFor, section));
  static Key headerFor(AttendanceRosterSectionKey section) =>
      ValueKey((AttendanceGroupedRosterKeys, #headerFor, section));
}
