import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingRecordingCard extends StatelessWidget {
  final Meeting meeting;

  const MeetingRecordingCard({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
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
              label: 'تسجيل التناول بجانب الحضور',
              value: _yesOrNo(meeting.showKodasCheckbox),
            ),
            const Divider(indent: 0, endIndent: 0),
            MeetingFactRow(
              key: MeetingRecordingCardKeys.autoAttendance,
              icon: const Icon(Symbols.fingerprint),
              label: 'التسجيل التلقائي بالبصمة',
              value: switch (schedule) {
                AutoAttendanceSchedule(:final weekdayName) =>
                  '$weekdayName، بتوقيت القاهرة',
                null => 'غير مفعّل',
              },
            ),
            if (schedule != null)
              AtLeastHalfWidthWrap(
                children: [
                  MeetingFact(
                    key: MeetingRecordingCardKeys.attendanceWindow,
                    label: 'وقت بصمة الحضور',
                    value: schedule.attendanceWindow.label,
                  ),
                  MeetingFact(
                    key: MeetingRecordingCardKeys.communionWindow,
                    label: 'وقت بصمة التناول',
                    value: schedule.communionWindow?.label ?? 'لا يوجد',
                  ),
                ],
              ),
            if (schedule != null && meeting.audience.includesServants)
              MeetingFactRow(
                key: MeetingRecordingCardKeys.recordsServants,
                label: 'تسجيل حضور الخدام بالبصمة',
                value: _yesOrNo(schedule.recordsServants),
              ),
          ],
        ),
      ),
    );
  }

  String _yesOrNo(bool isTrue) => isTrue ? 'نعم' : 'لا';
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
