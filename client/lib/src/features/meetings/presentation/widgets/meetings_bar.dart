import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_attendance_button.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_header.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meetings_bar_list.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsBar extends StatefulWidget {
  final List<Meeting>? meetings;
  final Meeting? attendanceMeeting;
  final bool canRecordAttendance;
  final ValueChanged<Meeting> onOpenAttendance;
  final VoidCallback onOpenStatistics;
  final void Function({required bool isArchived}) onOpenList;
  final ValueChanged<Meeting> onMeetingTap;
  final VoidCallback? onAddMeeting;

  const MeetingsBar({
    required this.meetings,
    required this.attendanceMeeting,
    required this.canRecordAttendance,
    required this.onOpenAttendance,
    required this.onOpenStatistics,
    required this.onOpenList,
    required this.onMeetingTap,
    this.onAddMeeting,
    super.key,
  });

  @override
  State<MeetingsBar> createState() => _MeetingsBarState();
}

class _MeetingsBarState extends State<MeetingsBar> {
  static const Object _storageIdentifier = (MeetingsBar, #isExpanded);

  final ExpansibleController _expansion = ExpansibleController();

  @override
  void initState() {
    super.initState();
    final wasExpanded = PageStorage.maybeOf(
      context,
    )?.readState(context, identifier: _storageIdentifier);
    if (wasExpanded == true) _expansion.expand();
  }

  @override
  Widget build(BuildContext context) {
    final byArchived = widget.meetings?.groupListsBy(
      (meeting) => meeting.isArchived,
    );
    final active = byArchived?[false] ?? const [];
    final archived = byArchived?[true] ?? const [];
    final hasSomethingToList = switch (widget.meetings) {
      null => false,
      [] => widget.onAddMeeting != null,
      _ => true,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card.outlined(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: ColorScheme.of(context).surfaceContainerHigh,
        child: Expansible(
          controller: _expansion,
          maintainState: false,
          headerBuilder: (_, expansion) => MeetingsBarHeader(
            attendanceButton: switch (widget.attendanceMeeting) {
              final meeting? => MeetingsBarAttendanceButton(
                key: MeetingsBarHeaderKeys.attendance,
                meeting: meeting,
                canRecord: widget.canRecordAttendance,
                onTap: () => widget.onOpenAttendance(meeting),
              ),
              null => null,
            },
            activeCount: active.length,
            showsMeetings: widget.meetings == null || hasSomethingToList,
            isExpanded: _expansion.isExpanded,
            expansion: expansion,
            onOpenStatistics: widget.onOpenStatistics,
            onToggleMeetings: widget.meetings == null ? null : _toggle,
          ),
          bodyBuilder: (_, _) => hasSomethingToList
              ? MeetingsBarList(
                  active: active,
                  archived: archived,
                  onOpenArchived: () => widget.onOpenList(isArchived: true),
                  onMeetingTap: widget.onMeetingTap,
                  onAddMeeting: widget.onAddMeeting,
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  void _toggle() {
    setState(_expansion.toggle);
    if (_expansion.isExpanded) widget.onOpenList(isArchived: false);
    PageStorage.maybeOf(context)?.writeState(
      context,
      _expansion.isExpanded,
      identifier: _storageIdentifier,
    );
  }

  @override
  void dispose() {
    _expansion.dispose();
    super.dispose();
  }
}
