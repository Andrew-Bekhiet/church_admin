import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class MeetingFactsCard extends StatelessWidget {
  final Meeting meeting;

  const MeetingFactsCard({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    final audience = MeetingFact(
      key: MeetingFactsCardKeys.audience,
      icon: Symbols.person,
      label: 'من يحضر الاجتماع',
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
                label: 'المجموعة',
                value: meeting.group?.name ?? 'لا يوجد',
              ),
              audience,
            ] else ...[
              MeetingFact(
                key: MeetingFactsCardKeys.owner,
                icon: Symbols.volunteer_activism,
                label: 'الخدمة',
                value: meeting.service?.name ?? 'لا يوجد',
              ),
              audience,
              MeetingFact(
                key: MeetingFactsCardKeys.studyYear,
                icon: Symbols.school,
                label: 'السنة الدراسية',
                value: meeting.studyYear?.name ?? 'كل السنوات',
              ),
              MeetingFact(
                key: MeetingFactsCardKeys.gender,
                icon: Symbols.wc,
                label: 'النوع',
                value: meeting.serviceGender.groupLabel,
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
