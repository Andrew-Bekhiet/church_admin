import 'package:church_admin/church_admin.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:material_ui/material_ui.dart';

class ViewMeetingDetails extends StatelessWidget {
  final Meeting meeting;
  final MeetingAction? runningAction;
  final VoidCallback? onSetDefault;
  final VoidCallback? onArchive;
  final VoidCallback? onRestore;

  const ViewMeetingDetails({
    required this.meeting,
    required this.runningAction,
    required this.onSetDefault,
    required this.onArchive,
    required this.onRestore,
    super.key,
  });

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
                ArchivedMeetingNotice(
                  key: ViewMeetingDetailsKeys.archivedNotice,
                  restoreButton: switch (onRestore) {
                    final onRestore? => MeetingActionButton(
                      key: ViewMeetingDetailsKeys.restoreButton,
                      label: 'إلغاء الأرشفة',
                      icon: Symbols.unarchive,
                      isRunning: runningAction == MeetingAction.restore,
                      onPressed: _unlessActionRuns(onRestore),
                    ),
                    null => null,
                  },
                ),
              MeetingFactsCard(meeting: meeting),
              MeetingRecordingCard(meeting: meeting),
              if (onSetDefault != null || onArchive != null)
                AtLeastHalfWidthWrap(
                  children: [
                    if (onSetDefault case final onSetDefault?)
                      MeetingActionButton(
                        key: ViewMeetingDetailsKeys.setDefaultButton,
                        label: 'جعله الافتراضي',
                        icon: Symbols.star,
                        isRunning: runningAction == MeetingAction.setDefault,
                        onPressed: _unlessActionRuns(onSetDefault),
                      ),
                    if (onArchive case final onArchive?)
                      MeetingActionButton(
                        key: ViewMeetingDetailsKeys.archiveButton,
                        label: 'أرشفة الاجتماع',
                        icon: Symbols.archive,
                        isRunning: runningAction == MeetingAction.archive,
                        onPressed: _unlessActionRuns(onArchive),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }

  VoidCallback? _unlessActionRuns(VoidCallback action) =>
      runningAction == null ? action : null;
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
  static const Key restoreButton = ValueKey((
    ViewMeetingDetailsKeys,
    #restoreButton,
  ));
  static const Key setDefaultButton = ValueKey((
    ViewMeetingDetailsKeys,
    #setDefaultButton,
  ));
  static const Key archiveButton = ValueKey((
    ViewMeetingDetailsKeys,
    #archiveButton,
  ));
}
