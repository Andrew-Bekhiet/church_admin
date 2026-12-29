import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/at_least_half_width_wrap.dart';
import 'package:church_admin/src/features/meetings/presentation/widgets/meeting_fact.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingFactsCard extends StatelessWidget {
  final Meeting meeting;

  const MeetingFactsCard({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings.factsCard;
    final audience = MeetingFact(
      key: MeetingFactsCardKeys.audience,
      icon: Symbols.person,
      label: texts.audience,
      value: meeting.audience.label,
    );

    return Card.outlined(
      margin: EdgeInsets.zero,
      color: ColorScheme.of(context).surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: AtLeastHalfWidthWrap(
          children: [
            if (meeting.isOfGroup) ...[
              MeetingFact(
                key: MeetingFactsCardKeys.owner,
                icon: Symbols.groups,
                label: texts.group,
                value: meeting.group?.name ?? texts.noOwner,
              ),
              audience,
            ] else ...[
              MeetingFact(
                key: MeetingFactsCardKeys.owner,
                icon: Symbols.volunteer_activism,
                label: texts.service,
                value: meeting.service?.name ?? texts.noOwner,
              ),
              audience,
              MeetingFact(
                key: MeetingFactsCardKeys.studyYear,
                icon: Symbols.school,
                label: texts.studyYear,
                value: meeting.studyYear?.name ?? texts.allStudyYears,
              ),
              MeetingFact(
                key: MeetingFactsCardKeys.gender,
                icon: Symbols.wc,
                label: texts.gender,
                value: Translations.of(context).entityKit
                    .genderGroup(gender: meeting.serviceGender),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

abstract final class MeetingFactsCardKeys extends WidgetKeys {
  static const Key owner = ValueKey((MeetingFactsCardKeys, #owner));
  static const Key audience = ValueKey((MeetingFactsCardKeys, #audience));
  static const Key studyYear = ValueKey((MeetingFactsCardKeys, #studyYear));
  static const Key gender = ValueKey((MeetingFactsCardKeys, #gender));
}
