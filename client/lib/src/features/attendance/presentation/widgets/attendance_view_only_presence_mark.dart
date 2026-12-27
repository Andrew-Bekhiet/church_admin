import 'package:church_admin/church_admin.dart';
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

    final isPresent = attendanceTime != null;
    final formattedTime = switch (attendanceTime) {
      final time? => DateFormat.jm('ar').format(time),
      null => null,
    };

    return AttendanceViewOnlyMark(
      isMarked: isPresent,
      markedIcon: const AttendanceCheckIcon(),
      iconColor: ColorScheme.of(context).onSurface,
      label: formattedTime ?? 'غائب',
      semanticsLabel: isPresent ? 'حاضر، $formattedTime' : 'غائب',
    );
  }
}
