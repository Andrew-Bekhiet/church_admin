import 'dart:async';

import 'package:church_admin/src/core/analytics/domain/models/analytics_event.dart';
import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/services/router/app_route.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/application/attendance_grouping.dart';
import 'package:church_admin/src/features/attendance/application/attendance_roster_audience_view.dart';
import 'package:church_admin/src/features/attendance/application/attendance_sorting.dart';
import 'package:church_admin/src/features/attendance/application/record_attendance_cubit.dart';
import 'package:church_admin/src/features/attendance/presentation/screens/select_meeting_bottom_sheet.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_audience_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_date_chip.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_overflow_menu.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/centered_unless_crowded_title_row.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_selector_button.dart';
import 'package:church_admin/src/features/attendance_export/domain/models/attendance_export_options.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/date_time_range_preset.dart';
import 'package:church_admin/src/features/data_analysis/domain/models/meetings_analysis_subject.dart';
import 'package:church_admin/src/features/fingerprint_attendance/application/fingerprint_last_sync_cubit.dart';
import 'package:church_admin/src/features/fingerprint_attendance/presentation/widgets/fingerprint_last_sync_indicator.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting_audience.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
  final bool canExportAttendance;
  final Set<DateTime> recordedDays;

  const AttendanceAppBar({
    required this.meeting,
    required this.selectedDate,
    required this.audienceView,
    required this.sorting,
    required this.grouping,
    required this.streakWindowDays,
    required this.canToggleAudience,
    required this.canExportAttendance,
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
                if (meeting.hasAutoAttendanceSchedule)
                  FingerprintLastSyncIndicator(
                    state: context.watch<FingerprintLastSyncCubit>().state,
                  ),
                AttendanceOverflowMenu(
                  openAnalysis: () => _openAnalysis(context, cubit),
                  openExport: canExportAttendance
                      ? () => _openExport(context)
                      : null,
                  sorting: sorting,
                  grouping: grouping,
                  streakWindowDays: streakWindowDays,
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

  void _openExport(BuildContext context) => unawaited(
    AttendanceExportRoute(
      meeting: meeting,
      initialOptions: AttendanceExportOptions(
        period: SingleDayDateTimeRangePreset(day: selectedDate),
        audience: audienceView.asServant
            ? MeetingAudience.onlyServants
            : MeetingAudience.onlyPersons,
      ),
    ).push(context),
  );

  void _openAnalysis(BuildContext context, RecordAttendanceCubit cubit) {
    final selectedDay = DateUtils.dateOnly(selectedDate);
    final rangePreset = selectedDay == DateUtils.dateOnly(DateTime.now())
        ? TodayDateTimeRangePreset()
        : SingleDayDateTimeRangePreset(day: selectedDay);

    cubit.trackForCurrentMeeting(
      (meeting) => AttendanceAnalysisOpen(meeting, rangePreset),
    );
    unawaited(
      MeetingsAnalysisRoute(
        title: Translations.of(context).attendance.appBar
            .analysisTitle(meetingName: meeting.name),
        initialRangePreset: rangePreset,
        subject: MeetingAnalysisSubject(meeting),
      ).push(context),
    );
  }
}

abstract final class AttendanceAppBarKeys extends WidgetKeys {
  static const Key meetingSelector = ValueKey((
    AttendanceAppBarKeys,
    #meetingSelector,
  ));
  static const Key dateChip = ValueKey((AttendanceAppBarKeys, #dateChip));
  static const Key audienceToggle = ValueKey((
    AttendanceAppBarKeys,
    #audienceToggle,
  ));
}
