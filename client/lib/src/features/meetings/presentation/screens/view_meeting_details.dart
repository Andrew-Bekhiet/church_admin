import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/attendance/presentation/widgets/meeting_color_stripe.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/archived_meeting_notice.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/default_meeting_badge.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_facts_card.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_recording_card.dart';
import 'package:material_ui/material_ui.dart';

class ViewMeetingDetails extends StatelessWidget {
  final Meeting meeting;

  const ViewMeetingDetails({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        MeetingColorStripe(
          color: meeting.color,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 20,
              end: 16,
              top: 8,
              bottom: 8,
            ),
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: 10,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    meeting.name,
                    key: ViewMeetingDetailsKeys.name,
                    style: TextTheme.of(context).headlineMedium,
                  ),
                  if (meeting.isDefault)
                    const DefaultMeetingBadge(
                      key: ViewMeetingDetailsKeys.defaultBadge,
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              if (meeting.isArchived)
                const ArchivedMeetingNotice(
                  key: ViewMeetingDetailsKeys.archivedNotice,
                ),
              MeetingFactsCard(meeting: meeting),
              MeetingRecordingCard(meeting: meeting),
            ],
          ),
        ),
      ],
    );
  }
}

abstract final class ViewMeetingDetailsKeys extends WidgetKeys {
  static const Key name = ValueKey((ViewMeetingDetailsKeys, #name));
  static const Key defaultBadge = ValueKey((
    ViewMeetingDetailsKeys,
    #defaultBadge,
  ));
  static const Key archivedNotice = ValueKey((
    ViewMeetingDetailsKeys,
    #archivedNotice,
  ));
}
