import 'package:church_admin/src/core/l10n/strings.g.dart';
import 'package:church_admin/src/core/widgets/confirmation_dialog.dart';
import 'package:church_admin/src/core/widgets/widget_keys.dart';
import 'package:church_admin/src/features/meetings/domain/models/meeting.dart';
import 'package:material_ui/material_ui.dart';

class ArchiveMeetingDialog extends StatelessWidget {
  final Meeting meeting;

  const ArchiveMeetingDialog({required this.meeting, super.key});

  @override
  Widget build(BuildContext context) {
    final texts = Translations.of(context).meetings.archiveDialog;

    return ConfirmationDialog(
      title: texts.title,
      explanation: [
        if (meeting.hasAutoAttendanceSchedule)
          texts.hiddenAndStopsAutoAttendance
        else
          texts.hidden,
        texts.canBeRestored,
      ].join('\n'),
      warning: meeting.isDefault
          ? Text(
              meeting.group == null
                  ? texts.serviceLosesDefault
                  : texts.groupLosesDefault,
              key: ArchiveMeetingDialogKeys.losesDefaultWarning,
            )
          : null,
      confirmLabel: texts.confirm,
    );
  }
}

abstract final class ArchiveMeetingDialogKeys extends WidgetKeys {
  static const Key losesDefaultWarning = ValueKey((
    ArchiveMeetingDialogKeys,
    #losesDefaultWarning,
  ));
}
