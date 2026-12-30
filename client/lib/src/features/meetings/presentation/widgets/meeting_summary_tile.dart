import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:church_admin/src/features/meetings/domain/models/auto_attendance_schedule.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/default_meeting_badge.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingSummaryTile extends StatelessWidget {
  static const double _halfGapBetweenStripes = 4;

  final Meeting meeting;
  final VoidCallback onTap;

  const MeetingSummaryTile({
    required this.meeting,
    required this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final detailsStyle = TextTheme.of(context).bodyMedium?.copyWith(
      color: ColorScheme.of(context).onSurfaceVariant,
    );
    final punchTimes = switch (meeting) {
      Meeting(isArchived: true) => null,
      Meeting(
        autoAttendanceSchedule: AutoAttendanceSchedule(
          :final weekdayName,
          :final attendanceWindow,
        ),
      ) =>
        Translations.of(context).meetings.summaryTile
            .punchTimes(weekday: weekdayName, window: attendanceWindow.label),
      _ => null,
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: _halfGapBetweenStripes),
      child: MeetingColorStripe(
        color: meeting.color,
        child: ListTile(
          onTap: onTap,
          minVerticalPadding: 6,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20),
          title: Wrap(
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(meeting.name, style: TextTheme.of(context).titleMedium),
              if (meeting.isDefault)
                DefaultMeetingBadge(
                  key: MeetingSummaryTileKeys.defaultBadgeFor(meeting.id),
                ),
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meeting.whoAttends,
                key: MeetingSummaryTileKeys.whoAttendsFor(meeting.id),
                style: detailsStyle,
              ),
              if (punchTimes != null)
                Row(
                  spacing: 4,
                  children: [
                    Icon(
                      Symbols.fingerprint,
                      size: 18,
                      color: detailsStyle?.color,
                    ),
                    Expanded(
                      child: Text(
                        punchTimes,
                        key: MeetingSummaryTileKeys.punchTimesFor(meeting.id),
                        style: detailsStyle,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

abstract final class MeetingSummaryTileKeys extends WidgetKeys {
  static Key selfFor(String meetingId) =>
      ValueKey((MeetingSummaryTileKeys, #selfFor, meetingId));
  static Key defaultBadgeFor(String meetingId) =>
      ValueKey((MeetingSummaryTileKeys, #defaultBadgeFor, meetingId));
  static Key whoAttendsFor(String meetingId) =>
      ValueKey((MeetingSummaryTileKeys, #whoAttendsFor, meetingId));
  static Key punchTimesFor(String meetingId) =>
      ValueKey((MeetingSummaryTileKeys, #punchTimesFor, meetingId));
}
