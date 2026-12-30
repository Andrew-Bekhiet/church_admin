import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/kodas_chalice_icon.dart';
import 'package:church_admin/src/features/meetings/domain/models/auto_attendance_schedule.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/at_least_half_width_wrap.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_fact.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_fact_row.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingRecordingCard extends StatelessWidget {
  final Meeting meeting;

  const MeetingRecordingCard({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings.recordingCard;
    final schedule = meeting.autoAttendanceSchedule;

    return Card.outlined(
      margin: EdgeInsets.zero,
      color: ColorScheme.of(context).surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            MeetingFactRow(
              key: MeetingRecordingCardKeys.showsCommunionCheckbox,
              icon: const KodasChaliceIcon(),
              label: texts.showsCommunionCheckbox,
              value: meeting.showKodasCheckbox ? texts.yes : texts.no,
            ),
            const Divider(indent: 0, endIndent: 0),
            MeetingFactRow(
              key: MeetingRecordingCardKeys.autoAttendance,
              icon: const Icon(Symbols.fingerprint),
              label: texts.autoAttendance,
              value: switch (schedule) {
                AutoAttendanceSchedule(:final weekdayName) =>
                  texts.weekdayInCairoTime(weekday: weekdayName),
                null => texts.autoAttendanceOff,
              },
            ),
            if (schedule != null)
              AtLeastHalfWidthWrap(
                children: [
                  MeetingFact(
                    key: MeetingRecordingCardKeys.attendanceWindow,
                    label: texts.attendanceWindow,
                    value: schedule.attendanceWindow.label,
                  ),
                  MeetingFact(
                    key: MeetingRecordingCardKeys.communionWindow,
                    label: texts.communionWindow,
                    value:
                        schedule.communionWindow?.label ??
                        texts.noCommunionWindow,
                  ),
                ],
              ),
            if (schedule != null && meeting.audience.includesServants)
              MeetingFactRow(
                key: MeetingRecordingCardKeys.recordsServants,
                label: texts.recordsServants,
                value: schedule.recordsServants ? texts.yes : texts.no,
              ),
          ],
        ),
      ),
    );
  }
}

abstract final class MeetingRecordingCardKeys extends WidgetKeys {
  static const Key showsCommunionCheckbox = ValueKey((
    MeetingRecordingCardKeys,
    #showsCommunionCheckbox,
  ));
  static const Key autoAttendance = ValueKey((
    MeetingRecordingCardKeys,
    #autoAttendance,
  ));
  static const Key attendanceWindow = ValueKey((
    MeetingRecordingCardKeys,
    #attendanceWindow,
  ));
  static const Key communionWindow = ValueKey((
    MeetingRecordingCardKeys,
    #communionWindow,
  ));
  static const Key recordsServants = ValueKey((
    MeetingRecordingCardKeys,
    #recordsServants,
  ));
}
