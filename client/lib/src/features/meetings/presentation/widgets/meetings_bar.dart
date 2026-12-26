import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:material_ui/material_ui.dart';

class MeetingsBar extends StatefulWidget {
  final List<Meeting>? meetings;
  final Meeting? defaultMeeting;
  final bool Function(Meeting meeting) mayRecordAttendanceOf;
  final ValueChanged<Meeting> onRecordAttendance;
  final VoidCallback onOpenStatistics;
  final ValueChanged<Meeting> onMeetingTap;

  const MeetingsBar({
    required this.meetings,
    required this.defaultMeeting,
    required this.mayRecordAttendanceOf,
    required this.onRecordAttendance,
    required this.onOpenStatistics,
    required this.onMeetingTap,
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
    final cannotTellNoneFromNoAccess = widget.meetings?.isEmpty ?? false;
    final hasSomethingToList = active.isNotEmpty || archived.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Card.outlined(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        color: ColorScheme.of(context).surfaceContainerHigh,
        child: Expansible(
          controller: _expansion,
          maintainState: false,
          headerBuilder: (context, expansion) => MeetingsBarHeader(
            meetingToRecord: [
              ?widget.defaultMeeting,
              ...active,
            ].firstWhereOrNull((meeting) => !meeting.isArchived),
            activeCount: active.length,
            showsMeetings: !cannotTellNoneFromNoAccess,
            isExpanded: _expansion.isExpanded,
            expansion: expansion,
            mayRecordAttendanceOf: widget.mayRecordAttendanceOf,
            onRecordAttendance: widget.onRecordAttendance,
            onOpenStatistics: widget.onOpenStatistics,
            onToggleMeetings: widget.meetings == null ? null : _toggle,
          ),
          bodyBuilder: (context, _) => hasSomethingToList
              ? MeetingsBarList(
                  active: active,
                  archived: archived,
                  onMeetingTap: widget.onMeetingTap,
                )
              : const SizedBox.shrink(),
        ),
      ),
    );
  }

  void _toggle() {
    setState(_expansion.toggle);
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
