import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// Stands in for the header of `TableCalendar`, whose arrows need a Material of
/// the framework above them, while the app builds with material_ui.
class AttendanceCalendarHeader extends StatelessWidget {
  static const double _titleSize = 17;

  final DateTime month;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  const AttendanceCalendarHeader({
    required this.month,
    required this.onPreviousMonth,
    required this.onNextMonth,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: InkWell(
            key: AttendanceCalendarHeaderKeys.previousMonth,
            onTap: onPreviousMonth,
            customBorder: const CircleBorder(),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Icon(Icons.chevron_left),
            ),
          ),
        ),
        Expanded(
          child: Text(
            DateFormat.yMMMM('ar_EG').format(month),
            key: AttendanceCalendarHeaderKeys.month,
            style: const TextStyle(fontSize: _titleSize),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: InkWell(
            key: AttendanceCalendarHeaderKeys.nextMonth,
            onTap: onNextMonth,
            customBorder: const CircleBorder(),
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Icon(Icons.chevron_right),
            ),
          ),
        ),
      ],
    );
  }
}

abstract final class AttendanceCalendarHeaderKeys extends WidgetKeys {
  static const Key previousMonth = ValueKey(
    (AttendanceCalendarHeaderKeys, #previousMonth),
  );
  static const Key month = ValueKey((AttendanceCalendarHeaderKeys, #month));
  static const Key nextMonth = ValueKey(
    (AttendanceCalendarHeaderKeys, #nextMonth),
  );
}
