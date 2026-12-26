import 'dart:async';

import 'package:church_admin/church_admin.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class AttendanceAppBar extends StatelessWidget {
  static const double _kAttendanceToolbarHeight = 96;

  final Meeting meeting;
  final DateTime selectedDate;
  final AttendanceRosterAudienceView audienceView;
  final AttendanceSorting sorting;
  final AttendanceGrouping grouping;
  final int streakWindowDays;
  final bool canToggleAudience;
  final Set<DateTime> recordedDays;
  final AttendanceRecordingMode mode;

  const AttendanceAppBar({
    required this.meeting,
    required this.selectedDate,
    required this.audienceView,
    required this.sorting,
    required this.grouping,
    required this.streakWindowDays,
    required this.canToggleAudience,
    required this.mode,
    this.recordedDays = const {},
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RecordAttendanceCubit>();

    return SliverAppBar(
      floating: true,
      snap: true,
      toolbarHeight: _kAttendanceToolbarHeight,
      titleSpacing: 8,
      leadingWidth: 28,
      centerTitle: true,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          CenteredUnlessCrowdedTitleRow(
            title: MeetingSelectorButton(
              key: AttendanceAppBarKeys.meetingSelector,
              meeting: meeting,
              onTap: () => _switchMeeting(context, cubit),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ?switch (mode) {
                  AttendanceRecordingMode.withoutRight =>
                    const AttendanceViewOnlyChip(
                      icon: Symbols.lock,
                      explanation: 'للعرض فقط، ليست لديك صلاحية تسجيل الحضور',
                    ),
                  AttendanceRecordingMode.viewingOldDay =>
                    const AttendanceViewOnlyChip(
                      icon: Symbols.visibility,
                      explanation:
                          'للعرض فقط. للتعديل، اختر '
                          '«${AttendanceOverflowMenu.startOldDayEditingLabel}» '
                          'من القائمة',
                    ),
                  AttendanceRecordingMode.recording ||
                  AttendanceRecordingMode.editingOldDay
                      when meeting.hasAutoAttendanceSchedule =>
                    FingerprintLastSyncIndicator(
                      state: context.watch<FingerprintLastSyncCubit>().state,
                    ),
                  AttendanceRecordingMode.recording ||
                  AttendanceRecordingMode.editingOldDay => null,
                },
                AttendanceOverflowMenu(
                  key: AttendanceAppBarKeys.overflowMenu,
                  openAnalysis: () => _openAnalysis(context, cubit),
                  sorting: sorting,
                  grouping: grouping,
                  streakWindowDays: streakWindowDays,
                  mode: mode,
                  onOldDayEditingChanged: (isOn) =>
                      _changeOldDayEditing(cubit, isOn: isOn),
                  onSortChanged: cubit.changeSorting,
                  onGroupingChanged: cubit.changeGrouping,
                  onStreakWindowChanged: cubit.changeStreakWindow,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              AttendanceDateChip(
                key: AttendanceAppBarKeys.dateChip,
                date: selectedDate,
                recordedDays: recordedDays,
                indicatorColor: meeting.color,
                onDateSelected: cubit.selectDate,
              ),
              if (canToggleAudience)
                AttendanceAudienceToggle(
                  key: AttendanceAppBarKeys.audienceToggle,
                  view: audienceView,
                  onToggle: cubit.toggleAudience,
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _changeOldDayEditing(
    RecordAttendanceCubit cubit, {
    required bool isOn,
  }) {
    cubit.changeOldDayEditing(isOn: isOn);
    final isEditingOldDay = switch (cubit.state) {
      RecordAttendanceLoaded(:final mode) =>
        mode == AttendanceRecordingMode.editingOldDay,
      RecordAttendanceLoading() => false,
    };
    if (!isEditingOldDay) return;

    scaffoldMessenger
      ..clearSnackBars()
      ..showSnackBar(
        const SnackBar(
          key: AttendanceAppBarKeys.oldDayEditingConfirmation,
          content: Text('يمكنك الآن تعديل حضور هذا اليوم'),
        ),
      );
  }

  Future<void> _switchMeeting(
    BuildContext context,
    RecordAttendanceCubit cubit,
  ) async {
    final selected = await SelectMeetingBottomSheet.show(
      context,
      currentMeeting: meeting,
    );
    if (selected == null) {
      cubit.trackForCurrentMeeting(AttendanceMeetingSelectorDismiss.new);

      return;
    }

    cubit.switchMeeting(selected);
  }

  void _openAnalysis(BuildContext context, RecordAttendanceCubit cubit) {
    final selectedDay = DateUtils.dateOnly(selectedDate);
    final rangePreset = selectedDay == DateUtils.dateOnly(DateTime.now())
        ? TodayDateTimeRangePreset()
        : CustomDateTimeRangePreset(
            range: DateTimeRange(start: selectedDay, end: selectedDay),
          );

    cubit.trackForCurrentMeeting(
      (meeting) => AttendanceAnalysisOpen(meeting, rangePreset),
    );
    unawaited(
      MeetingsAnalysisRoute(
        title: 'احصائيات ${meeting.name}',
        initialRangePreset: rangePreset,
        subject: MeetingAnalysisSubject(meeting),
      ).push(context),
    );
  }
}

abstract final class AttendanceAppBarKeys extends WidgetKeys {
  static const Key meetingSelector = ValueKey(
    'Attendance App Bar Meeting Selector Key',
  );
  static const Key dateChip = ValueKey('Attendance App Bar Date Chip Key');
  static const Key audienceToggle = ValueKey(
    'Attendance App Bar Audience Toggle Key',
  );
  static const Key overflowMenu = ValueKey((
    AttendanceAppBarKeys,
    #overflowMenu,
  ));
  static const Key oldDayEditingConfirmation = ValueKey((
    AttendanceAppBarKeys,
    #oldDayEditingConfirmation,
  ));
}
