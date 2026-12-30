import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_check_icon.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_labelled_toggle.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/attendance_view_only_mark.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

class AttendanceViewOnlyPresenceMark extends StatelessWidget {
  final bool haveDayRecordsArrived;
  final DateTime? attendanceTime;

  const AttendanceViewOnlyPresenceMark({
    required this.haveDayRecordsArrived,
    required this.attendanceTime,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (!haveDayRecordsArrived) {
      return const SizedBox(width: AttendanceLabelledToggle.totalWidth);
    }

    final texts = Translations.of(context).attendance.presenceMark;
    final formattedTime = switch (attendanceTime) {
      final time? => DateFormat.jm('ar').format(time),
      null => null,
    };

    return AttendanceViewOnlyMark(
      isMarked: formattedTime != null,
      markedIcon: const AttendanceCheckIcon(),
      iconColor: ColorScheme.of(context).onSurface,
      label: formattedTime ?? texts.absent,
      semanticsLabel: switch (formattedTime) {
        final time? => texts.presentAt(time: time),
        null => texts.absent,
      },
    );
  }
}
